import { Router } from "express";
import { recordActivity } from "../activity/record.js";
import { requireUser } from "../auth.js";
import { query } from "../db.js";
import type { Task } from "../types.js";

export const tasksRouter = Router();

tasksRouter.get("/projects/:projectId/tasks", requireUser, async (req, res) => {
  const tasks = await query<Task>(
    `SELECT t.id, t.title, t.status, t.assignee_id
       FROM tasks t JOIN projects p ON p.id = t.project_id
      WHERE t.project_id = $1 AND p.workspace_id = $2
      ORDER BY t.updated_at DESC LIMIT 500`,
    [req.params.projectId, req.user!.workspaceId],
  );
  res.json({ tasks });
});

tasksRouter.get("/tasks/:id", requireUser, async (req, res) => {
  const [task] = await query<Task>("SELECT id, title, status, assignee_id FROM tasks WHERE id = $1", [req.params.id]);
  if (!task) return res.status(404).json({ error: "not_found" });
  res.json(task);
});

tasksRouter.patch("/tasks/:id", requireUser, async (req, res) => {
  const { status } = req.body as { status?: Task["status"] };
  if (status !== "todo" && status !== "doing" && status !== "done") return res.status(400).json({ error: "invalid_status" });
  const [task] = await query<Task & { project_id: string }>(
    `UPDATE tasks t SET status = $1, updated_at = now()
       FROM projects p
      WHERE t.id = $2 AND p.id = t.project_id AND p.workspace_id = $3
      RETURNING t.id, t.title, t.status, t.assignee_id, t.project_id`,
    [status, req.params.id, req.user!.workspaceId],
  );
  if (!task) return res.status(404).json({ error: "not_found" });
  await recordActivity({
    workspaceId: req.user!.workspaceId,
    actorId: req.user!.id,
    projectId: task.project_id,
    taskId: task.id,
    kind: "task.status_changed",
    detail: { to: task.status },
  });
  res.json(task);
});
