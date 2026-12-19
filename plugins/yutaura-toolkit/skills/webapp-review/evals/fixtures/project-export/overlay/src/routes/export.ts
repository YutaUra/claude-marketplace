import { Router } from "express";
import { requireUser } from "../auth.js";
import { query } from "../db.js";

export const exportRouter = Router();

type Row = { id: string; title: string; status: string; assignee_email: string | null; updated_at: Date };

const MAX_ROWS = 50_000;

function csvCell(value: string): string {
  // 表計算ソフトで式として解釈されないよう、先頭の = + - @ をエスケープする
  const safe = /^[=+\-@\t\r]/.test(value) ? `'${value}` : value;
  return `"${safe.replace(/"/g, '""')}"`;
}

exportRouter.get("/projects/:id/export.csv", requireUser, async (req, res) => {
  const canSeeEmail = req.user!.role === "owner" || req.user!.role === "admin";
  const rows = await query<Row>(
    `SELECT t.id, t.title, t.status, u.email AS assignee_email, t.updated_at
       FROM tasks t
       LEFT JOIN users u ON u.id = t.assignee_id
      WHERE t.project_id = $1
      ORDER BY t.updated_at DESC
      LIMIT $2`,
    [req.params.id, MAX_ROWS],
  );
  const header = canSeeEmail ? ["id", "title", "status", "assignee_email", "updated_at"] : ["id", "title", "status", "updated_at"];
  const lines = [header.join(",")];
  for (const r of rows) {
    const cells = [r.id, r.title, r.status];
    if (canSeeEmail) cells.push(r.assignee_email ?? "");
    cells.push(r.updated_at.toISOString());
    lines.push(cells.map(csvCell).join(","));
  }
  res.setHeader("Content-Type", "text/csv; charset=utf-8");
  res.setHeader("Content-Disposition", 'attachment; filename="tasks.csv"');
  res.send(lines.join("\n"));
});
