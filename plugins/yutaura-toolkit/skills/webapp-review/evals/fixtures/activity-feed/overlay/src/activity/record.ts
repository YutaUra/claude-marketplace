import { query } from "../db.js";
import { logger } from "../logger.js";

export type ActivityInput = {
  workspaceId: string;
  actorId: string;
  projectId: string;
  taskId: string;
  kind: "task.status_changed";
  detail: { to: string };
};

export async function recordActivity(input: ActivityInput): Promise<void> {
  try {
    await query(
      `INSERT INTO activities (workspace_id, actor_id, project_id, task_id, kind, detail)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [input.workspaceId, input.actorId, input.projectId, input.taskId, input.kind, JSON.stringify(input.detail)],
    );
  } catch (err) {
    logger.warn({ kind: input.kind, taskId: input.taskId, err: String(err) }, "activity_record_failed");
  }
}
