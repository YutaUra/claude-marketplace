type Fields = Record<string, unknown>;

function write(level: "info" | "warn" | "error", fields: Fields, msg: string) {
  process.stdout.write(JSON.stringify({ level, msg, time: new Date().toISOString(), ...fields }) + "\n");
}

export const logger = {
  info: (fields: Fields, msg: string) => write("info", fields, msg),
  warn: (fields: Fields, msg: string) => write("warn", fields, msg),
  error: (fields: Fields, msg: string) => write("error", fields, msg),
};
