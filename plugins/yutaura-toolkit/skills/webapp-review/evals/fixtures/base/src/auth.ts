import type { NextFunction, Request, Response } from "express";
import { query } from "./db.js";
import type { CurrentUser, Role } from "./types.js";

declare module "express-serve-static-core" {
  interface Request {
    user?: CurrentUser;
  }
}

export async function requireUser(req: Request, res: Response, next: NextFunction) {
  const sid = req.cookies?.sid;
  if (!sid) return res.status(401).json({ error: "unauthenticated" });
  const rows = await query<CurrentUser>(
    `SELECT u.id, m.workspace_id AS "workspaceId", m.role, u.email
       FROM sessions s
       JOIN users u ON u.id = s.user_id
       JOIN memberships m ON m.user_id = u.id AND m.workspace_id = s.workspace_id
      WHERE s.id = $1 AND s.expires_at > now()`,
    [sid],
  );
  if (rows.length === 0) return res.status(401).json({ error: "unauthenticated" });
  req.user = rows[0];
  next();
}

export function requireRole(...roles: Role[]) {
  return (req: Request, res: Response, next: NextFunction) => {
    if (!req.user || !roles.includes(req.user.role)) return res.status(403).json({ error: "forbidden" });
    next();
  };
}
