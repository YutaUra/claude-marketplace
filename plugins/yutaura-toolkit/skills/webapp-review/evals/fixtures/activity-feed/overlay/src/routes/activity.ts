import { Router } from "express";
import { requireUser } from "../auth.js";
import { cached } from "../cache.js";
import { query } from "../db.js";

export const activityRouter = Router();

const FEED_TTL_MS = 60_000;
const FEED_LIMIT = 50;

type ActivityItem = {
  id: string;
  kind: string;
  projectId: string;
  taskId: string;
  taskTitle: string;
  actorName: string;
  detail: { to: string };
  createdAt: string;
};

activityRouter.get("/activity", requireUser, async (req, res) => {
  const workspaceId = req.user!.workspaceId;
  const items = await cached(`activity:${workspaceId}`, FEED_TTL_MS, () =>
    query<ActivityItem>(
      `SELECT a.id, a.kind, a.project_id AS "projectId", a.task_id AS "taskId", t.title AS "taskTitle",
              u.display_name AS "actorName", a.detail, a.created_at AS "createdAt"
         FROM activities a
         JOIN users u ON u.id = a.actor_id
         JOIN tasks t ON t.id = a.task_id
        WHERE a.workspace_id = $1
        ORDER BY a.created_at DESC
        LIMIT $2`,
      [workspaceId, FEED_LIMIT],
    ),
  );
  res.json({ items });
});
