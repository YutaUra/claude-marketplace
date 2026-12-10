export interface StandaloneInput {
  template: string;
  viewerSource: string;
  glb: Uint8Array;
  config: unknown;
  title: string;
}

const MARKERS = {
  title: "{{TITLE}}",
  viewerSource: "/*__VIEWER_SOURCE__*/",
  config: "/*__CONFIG__*/null",
  glb: "__GLB_BASE64__",
} as const;

// JSON の中で < が現れるのは文字列の中だけなので、Unicode エスケープ（バックスラッシュ + u003c）に
// 置き換えても値は変わらず、</script> で script 要素が閉じるのを防げる
const JSON_LT_ESCAPE = "\\" + "u003c";

export function renderStandalone({ template, viewerSource, glb, config, title }: StandaloneInput): string {
  for (const marker of Object.values(MARKERS)) {
    if (template.split(marker).length !== 2) throw new Error(`テンプレートに目印 ${marker} がちょうど 1 つ必要`);
  }
  const replacements: Record<string, string> = {
    [MARKERS.title]: escapeHtml(title),
    [MARKERS.viewerSource]: escapeScriptEnd(viewerSource),
    [MARKERS.config]: JSON.stringify(config).replaceAll("<", JSON_LT_ESCAPE),
    [MARKERS.glb]: Buffer.from(glb).toString("base64"),
  };
  // replace(文字列) は置換後の文字列中の $& などを展開してしまうため、split / join で置き換える
  return Object.entries(replacements).reduce((html, [marker, value]) => html.split(marker).join(value), template);
}

function escapeHtml(text: string): string {
  return text.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;").replaceAll('"', "&quot;");
}

function escapeScriptEnd(source: string): string {
  return source.replace(/<\/script/gi, "<\\/script");
}
