#!/usr/bin/env bun
import { basename } from "node:path";
import { parseArgs } from "node:util";
import { resolveConfig } from "../assets/glb-viewer.js";
import { renderStandalone } from "./lib/standalone.ts";

const USAGE = "usage: bun build-standalone.ts --glb <model.glb> --out <viewer.html> [--config <config.json>] [--title <title>]";

const { values } = parseArgs({
  options: {
    glb: { type: "string" },
    out: { type: "string" },
    config: { type: "string" },
    title: { type: "string" },
  },
});
if (!values.glb || !values.out) {
  console.error(USAGE);
  process.exit(2);
}

const config = values.config ? await Bun.file(values.config).json() : {};
// 設定の誤りはブラウザで開いてから気づくと原因を追いにくいので、生成時に同じ検証を通しておく
resolveConfig(config);

const assets = new URL("../assets/", import.meta.url);
const html = renderStandalone({
  template: await Bun.file(new URL("standalone.html", assets)).text(),
  viewerSource: await Bun.file(new URL("glb-viewer.js", assets)).text(),
  glb: new Uint8Array(await Bun.file(values.glb).arrayBuffer()),
  config,
  title: values.title ?? basename(values.glb),
});
await Bun.write(values.out, html);
console.log(`${values.out} (${html.length} bytes)`);
