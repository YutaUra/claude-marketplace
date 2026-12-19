import { query } from "./db.js";

export async function writeAudit(workspaceId: string, actorId: string, action: string, target: string) {
  await query("INSERT INTO audit_logs (workspace_id, actor_id, action, target) VALUES ($1, $2, $3, $4)", [
    workspaceId,
    actorId,
    action,
    target,
  ]);
}
