import { describe, expect, test } from "bun:test";
import {
  defaultViews,
  formatDimensions,
  isPickable,
  lengthToMeters,
  resolveConfig,
  toThreePoint,
} from "../../assets/glb-viewer.js";

describe("resolveConfig", () => {
  test("何も指定しないと glTF 本来の座標（Y が上・メートル）とツールバー表示が既定になる", () => {
    const config = resolveConfig();

    expect(config.coords).toEqual({ up: "y", unit: "m" });
    expect(config.toolbar).toBe(true);
    expect(config.clip).toBeNull();
    expect(config.views).toBeNull();
  });

  test("指定した項目だけが上書きされ、残りは既定値のまま", () => {
    const config = resolveConfig({ coords: { up: "z", unit: "cm" }, toolbar: false });

    expect(config.coords).toEqual({ up: "z", unit: "cm" });
    expect(config.toolbar).toBe(false);
    expect(config.displayUnit).toBe("cm");
  });

  test("clip を指定すると有効状態と既定のボタン名が補われる", () => {
    const config = resolveConfig({ coords: { up: "z", unit: "cm" }, clip: { parts: ["walls"], height: 110 } });

    expect(config.clip).toEqual({ parts: ["walls"], height: 110, enabled: true, label: "110cm でカット" });
  });

  test("未対応の上方向を指定するとエラーになる", () => {
    expect(() => resolveConfig({ coords: { up: "x", unit: "m" } })).toThrow("coords.up");
  });

  test("未対応の単位を指定するとエラーになる", () => {
    expect(() => resolveConfig({ coords: { up: "y", unit: "km" } })).toThrow("coords.unit");
  });

  test("clip に parts が無いとエラーになる", () => {
    expect(() => resolveConfig({ clip: { height: 1 } })).toThrow("clip.parts");
  });
});

describe("lengthToMeters", () => {
  test("cm と mm をメートルに換算する", () => {
    expect(lengthToMeters(110, "cm")).toBeCloseTo(1.1);
    expect(lengthToMeters(250, "mm")).toBeCloseTo(0.25);
    expect(lengthToMeters(2, "m")).toBe(2);
  });
});

describe("toThreePoint", () => {
  test("Z が上・cm の点は、three.js の Y が上・メートルの点に変換される", () => {
    const point = toThreePoint([100, 200, 45], { up: "z", unit: "cm" });

    expect(point[0]).toBeCloseTo(1);
    expect(point[1]).toBeCloseTo(0.45);
    expect(point[2]).toBeCloseTo(-2);
  });

  test("Y が上・メートルの点はそのまま返る", () => {
    expect(toThreePoint([1, 2, 3], { up: "y", unit: "m" })).toEqual([1, 2, 3]);
  });
});

describe("defaultViews", () => {
  const box = { min: [0, 0, -4], max: [4, 2, 0] };

  test("俯瞰・真上・正面の 3 視点が、モデルの中心を注視点として作られる", () => {
    const views = defaultViews(box);

    expect(Object.keys(views)).toEqual(["iso", "top", "front"]);
    for (const view of Object.values(views)) expect(view.target).toEqual([2, 1, -2]);
  });

  test("真上の視点は中心の真上（Y 方向）にある", () => {
    const { top } = defaultViews(box);

    expect(top.position[0]).toBeCloseTo(2);
    expect(top.position[1]).toBeGreaterThan(box.max[1]);
  });
});

describe("formatDimensions", () => {
  test("three.js のサイズ（メートル）を 幅・奥行・高さ の表示単位に直す", () => {
    expect(formatDimensions([1, 0.45, 2], "cm")).toBe("幅 100 × 奥行 200 × 高さ 45 cm");
  });

  test("mm 表示では整数の mm で出す", () => {
    expect(formatDimensions([0.1234, 0.05, 0.2], "mm")).toBe("幅 123 × 奥行 200 × 高さ 50 mm");
  });
});

describe("isPickable", () => {
  test("指定が無ければ全部品を選択できる", () => {
    expect(isPickable("walls", {})).toBe(true);
  });

  test("exclude に含まれる部品は選択できない", () => {
    expect(isPickable("walls", { exclude: ["walls", "floor"] })).toBe(false);
    expect(isPickable("bed", { exclude: ["walls", "floor"] })).toBe(true);
  });

  test("include があれば、それに含まれる部品だけ選択できる", () => {
    expect(isPickable("bed", { include: ["bed"] })).toBe(true);
    expect(isPickable("desk", { include: ["bed"] })).toBe(false);
  });
});
