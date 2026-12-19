import { Router } from "express";
import { writeAudit } from "../audit.js";
import { requireRole, requireUser } from "../auth.js";
import { createCharge } from "../billing/client.js";
import { query } from "../db.js";

export const upgradeRouter = Router();

const PRO_PRICE_YEN = 4800;

upgradeRouter.post("/projects/:id/upgrade", requireUser, requireRole("owner", "admin"), async (req, res) => {
  const [project] = await query<{ id: string; plan: string; billing_customer_id: string }>(
    `SELECT p.id, p.plan, w.billing_customer_id
       FROM projects p JOIN workspaces w ON w.id = p.workspace_id
      WHERE p.id = $1 AND p.workspace_id = $2`,
    [req.params.id, req.user!.workspaceId],
  );
  if (!project) return res.status(404).json({ error: "not_found" });
  if (project.plan === "pro") return res.status(409).json({ error: "already_pro" });

  const charge = await createCharge({
    customerId: project.billing_customer_id,
    amountYen: PRO_PRICE_YEN,
    description: `tasklane Pro: project ${project.id}`,
  });
  await query("UPDATE projects SET plan = 'pro', upgraded_charge_id = $2 WHERE id = $1", [project.id, charge.id]);
  await writeAudit(req.user!.workspaceId, req.user!.id, "project.upgrade", project.id);
  res.json({ plan: "pro", chargeId: charge.id });
});
