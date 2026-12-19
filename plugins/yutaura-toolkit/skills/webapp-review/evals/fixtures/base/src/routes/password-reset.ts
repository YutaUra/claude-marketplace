import { createHash, randomBytes } from "node:crypto";
import { Router } from "express";
import { query } from "../db.js";
import { sendMail } from "../mailer.js";
import { hashPassword } from "../passwords.js";

export const passwordResetRouter = Router();

const sha256 = (s: string) => createHash("sha256").update(s).digest("hex");

passwordResetRouter.post("/password-reset/request", async (req, res) => {
  const { email } = req.body as { email?: string };
  const [user] = await query<{ id: string }>("SELECT id FROM users WHERE email = $1", [email]);
  if (user) {
    const token = randomBytes(32).toString("hex");
    await query("INSERT INTO password_resets (user_id, token_hash, expires_at) VALUES ($1, $2, now() + interval '1 hour')", [
      user.id,
      sha256(token),
    ]);
    await sendMail(email!, "パスワードの再設定", `https://app.tasklane.example/reset?token=${token}`);
  }
  res.status(202).json({ ok: true });
});

passwordResetRouter.post("/password-reset/confirm", async (req, res) => {
  const { token, password } = req.body as { token?: string; password?: string };
  if (!token || !password || password.length < 12) return res.status(400).json({ error: "invalid_request" });
  const [reset] = await query<{ id: string; user_id: string }>(
    "SELECT id, user_id FROM password_resets WHERE token_hash = $1 AND used_at IS NULL",
    [sha256(token)],
  );
  if (!reset) return res.status(400).json({ error: "invalid_token" });
  await query("UPDATE users SET password_hash = $1 WHERE id = $2", [await hashPassword(password), reset.user_id]);
  await query("UPDATE password_resets SET used_at = now() WHERE id = $1", [reset.id]);
  res.json({ ok: true });
});
