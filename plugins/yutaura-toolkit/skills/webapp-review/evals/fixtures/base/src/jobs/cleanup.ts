import { query } from "../db.js";
import { logger } from "../logger.js";

export async function nightlyCleanup() {
  await query("DELETE FROM sessions WHERE expires_at < now()");
  await query("DELETE FROM password_resets WHERE expires_at < now() - interval '7 days'");
  logger.info({}, "nightly_cleanup_done");
}
