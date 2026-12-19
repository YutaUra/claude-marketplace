import { createHash, randomBytes } from "node:crypto";
import { Router } from "express";
import { writeAudit } from "../audit.js";
import { requireRole, requireUser } from "../auth.js";
import { query } from "../db.js";
import { logger } from "../logger.js";
import { sendMail } from "../mailer.js";

export const invitationsRouter = Router();

const sha256 = (s: string) => createHash("sha256").update(s).digest("hex");

invitationsRouter.post("/invitations", requireUser, requireRole("owner", "admin"), async (req, res) => {
  const { email, role } = req.body as { email?: string; role?: string };
  if (!email || !email.includes("@") || !role) return res.status(400).json({ error: "invalid_request" });

  const token = randomBytes(32).toString("hex");
  const [inv] = await query<{ id: string }>(
    `INSERT INTO invitations (workspace_id, email, role, token_hash, invited_by, expires_at)
     VALUES ($1, $2, $3, $4, $5, now() + interval '7 days') RETURNING id`,
    [req.user!.workspaceId, email, role, sha256(token), req.user!.id],
  );
  try {
    await sendMail(email, "tasklane への招待", `https://app.tasklane.example/invitations/accept?token=${token}`);
  } catch (err) {
    await query("DELETE FROM invitations WHERE id = $1", [inv.id]);
    logger.error({ invitationId: inv.id, err: String(err) }, "invitation_mail_failed");
    return res.status(502).json({ error: "mail_failed" });
  }
  await writeAudit(req.user!.workspaceId, req.user!.id, "invitation.create", inv.id);
  res.status(201).json({ id: inv.id });
});

invitationsRouter.post("/invitations/accept", requireUser, async (req, res) => {
  const { token } = req.body as { token?: string };
  if (!token) return res.status(400).json({ error: "invalid_request" });
  const [inv] = await query<{ id: string; workspace_id: string; role: string }>(
    "SELECT id, workspace_id, role FROM invitations WHERE token_hash = $1 AND accepted_at IS NULL",
    [sha256(token)],
  );
  if (!inv) return res.status(400).json({ error: "invalid_token" });
  await query(
    `INSERT INTO memberships (user_id, workspace_id, role) VALUES ($1, $2, $3)
     ON CONFLICT (user_id, workspace_id) DO NOTHING`,
    [req.user!.id, inv.workspace_id, inv.role],
  );
  await query("UPDATE invitations SET accepted_at = now() WHERE id = $1", [inv.id]);
  await writeAudit(inv.workspace_id, req.user!.id, "invitation.accept", inv.id);
  res.json({ workspaceId: inv.workspace_id });
});
