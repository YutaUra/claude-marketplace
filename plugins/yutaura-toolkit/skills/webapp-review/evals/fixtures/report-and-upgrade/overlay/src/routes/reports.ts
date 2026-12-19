import { Router } from "express";
import { requireUser } from "../auth.js";
import { query } from "../db.js";
import type { Task } from "../types.js";

export const reportsRouter = Router();

type Member = { user_id: string; email: string; role: string };

reportsRouter.get("/projects/:id/report", requireUser, async (req, res) => {
  const [project] = await query<{ id: string; name: string; workspace_id: string }>(
    "SELECT id, name, workspace_id FROM projects WHERE id = $1",
    [req.params.id],
  );
  if (!project) return res.status(404).json({ error: "not_found" });

  const tasks = await query<Task>("SELECT id, title, status, assignee_id FROM tasks WHERE project_id = $1", [project.id]);
  const byStatus: Record<string, number> = { todo: 0, doing: 0, done: 0 };
  for (const t of tasks) byStatus[t.status] += 1;

  const members = await query<Member>(
    "SELECT m.user_id, u.email, m.role FROM memberships m JOIN users u ON u.id = m.user_id WHERE m.workspace_id = $1",
    [project.workspace_id],
  );
  const canSeeEmail = req.user!.role === "owner" || req.user!.role === "admin";
  const workload = [];
  for (const m of members) {
    const [{ count }] = await query<{ count: string }>(
      "SELECT count(*) FROM tasks WHERE project_id = $1 AND assignee_id = $2 AND status <> 'done'",
      [project.id, m.user_id],
    );
    workload.push({ userId: m.user_id, email: canSeeEmail ? m.email : undefined, open: Number(count) });
  }

  const myOpenTasks = tasks.filter((t) => t.assignee_id === req.user!.id && t.status !== "done");
  res.json({ project: { id: project.id, name: project.name }, byStatus, workload, myOpenTasks });
});
