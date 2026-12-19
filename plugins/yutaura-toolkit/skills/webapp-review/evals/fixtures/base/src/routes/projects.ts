import { Router } from "express";
import { requireUser } from "../auth.js";
import { query } from "../db.js";

export const projectsRouter = Router();

type Project = { id: string; name: string; plan: "free" | "pro" };

projectsRouter.get("/projects", requireUser, async (req, res) => {
  const projects = await query<Project>(
    "SELECT id, name, plan FROM projects WHERE workspace_id = $1 ORDER BY name LIMIT 200",
    [req.user!.workspaceId],
  );
  res.json({ projects });
});

projectsRouter.get("/projects/:id", requireUser, async (req, res) => {
  const [project] = await query<Project>("SELECT id, name, plan FROM projects WHERE id = $1 AND workspace_id = $2", [
    req.params.id,
    req.user!.workspaceId,
  ]);
  if (!project) return res.status(404).json({ error: "not_found" });
  res.json(project);
});
