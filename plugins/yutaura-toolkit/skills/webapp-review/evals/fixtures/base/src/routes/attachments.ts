import { Router } from "express";
import { requireUser } from "../auth.js";
import { query } from "../db.js";
import { signedUrl } from "../storage.js";

export const attachmentsRouter = Router();

type Attachment = { id: string; project_id: string; filename: string; storage_key: string };

attachmentsRouter.get("/attachments/:id", requireUser, async (req, res) => {
  const [att] = await query<Attachment>("SELECT id, project_id, filename, storage_key FROM attachments WHERE id = $1", [
    req.params.id,
  ]);
  if (!att) return res.status(404).json({ error: "not_found" });
  res.json({ id: att.id, filename: att.filename, url: signedUrl(att.storage_key, 300) });
});
