import { describe, expect, test } from "bun:test";
import { renderStandalone } from "./standalone.ts";

const TEMPLATE = [
  "<title>{{TITLE}}</title>",
  "<script type=\"module\">",
  "/*__VIEWER_SOURCE__*/",
  "const config = /*__CONFIG__*/null;",
  "const glb = \"__GLB_BASE64__\";",
  "</script>",
].join("\n");

describe("renderStandalone", () => {
  test("テンプレートの目印が、タイトル・ビューアのコード・設定・glb に置き換わる", () => {
    const html = renderStandalone({
      template: TEMPLATE,
      viewerSource: "export function mountGlbViewer() {}",
      glb: new Uint8Array([1, 2, 3]),
      config: { toolbar: false },
      title: "部屋",
    });

    expect(html).toContain("<title>部屋</title>");
    expect(html).toContain("export function mountGlbViewer() {}");
    expect(html).toContain('const config = {"toolbar":false};');
    expect(html).toContain('const glb = "AQID";');
    expect(html).not.toContain("__");
  });

  test("設定に </script> が含まれていても、script 要素が途中で閉じない", () => {
    const html = renderStandalone({
      template: TEMPLATE,
      viewerSource: "",
      glb: new Uint8Array([0]),
      config: { labels: { bed: "</script><img src=x>" } },
      title: "t",
    });

    expect(html.match(/<\/script>/g)?.length).toBe(1);
  });

  test("ビューアのコードに </script> が含まれていても、script 要素が途中で閉じない", () => {
    const html = renderStandalone({
      template: TEMPLATE,
      viewerSource: 'const s = "</script>";',
      glb: new Uint8Array([0]),
      config: {},
      title: "t",
    });

    expect(html.match(/<\/script>/g)?.length).toBe(1);
  });

  test("タイトルの HTML 特殊文字はエスケープされる", () => {
    const html = renderStandalone({ template: TEMPLATE, viewerSource: "", glb: new Uint8Array([0]), config: {}, title: "<b>&" });

    expect(html).toContain("<title>&lt;b&gt;&amp;</title>");
  });

  test("テンプレートに目印が欠けているとエラーになる", () => {
    const broken = TEMPLATE.replace("/*__CONFIG__*/null", "null");

    expect(() =>
      renderStandalone({ template: broken, viewerSource: "", glb: new Uint8Array([0]), config: {}, title: "t" }),
    ).toThrow("__CONFIG__");
  });
});
