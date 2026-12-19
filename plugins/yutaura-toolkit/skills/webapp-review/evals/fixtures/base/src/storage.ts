import { createHmac } from "node:crypto";

const BUCKET_URL = process.env.STORAGE_URL ?? "https://files.example.invalid";

export function signedUrl(key: string, ttlSeconds: number): string {
  const expires = Math.floor(Date.now() / 1000) + ttlSeconds;
  const sig = createHmac("sha256", process.env.STORAGE_SIGNING_KEY ?? "").update(`${key}:${expires}`).digest("hex");
  return `${BUCKET_URL}/${encodeURIComponent(key)}?expires=${expires}&sig=${sig}`;
}
