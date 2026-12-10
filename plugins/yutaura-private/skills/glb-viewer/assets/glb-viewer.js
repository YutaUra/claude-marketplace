// three.js を先頭で静的 import しない理由:
// 純粋関数（resolveConfig など）を bun test から three.js なしで読み込めるようにするため。
// ブラウザでは動的 import でも importmap の "three" が解決される。

const UNIT_TO_METERS = { m: 1, cm: 0.01, mm: 0.001 };
const UP_AXES = ["y", "z"];
const STYLE_ELEMENT_ID = "glbv-style";
const TAP_MAX_MOVE_PX = 5;
const DEFAULT_HINT = "ドラッグで回転・ピンチ/ホイールでズーム・右ドラッグ/2 本指で移動。部品をタップすると寸法を表示。";

export function resolveConfig(input = {}) {
  const coords = { up: "y", unit: "m", ...(input.coords ?? {}) };
  if (!UP_AXES.includes(coords.up)) throw new Error(`coords.up は "y" か "z" を指定する: ${coords.up}`);
  if (!(coords.unit in UNIT_TO_METERS)) throw new Error(`coords.unit は m / cm / mm を指定する: ${coords.unit}`);

  return {
    coords,
    displayUnit: input.displayUnit ?? (coords.unit === "m" ? "cm" : coords.unit),
    toolbar: input.toolbar ?? true,
    info: input.info ?? true,
    height: input.height ?? "460px",
    views: input.views ?? null,
    initialView: input.initialView ?? null,
    clip: resolveClip(input.clip, coords),
    labels: input.labels ?? {},
    pick: input.pick ?? {},
    shadows: input.shadows ?? true,
  };
}

function resolveClip(clip, coords) {
  if (!clip) return null;
  if (!Array.isArray(clip.parts) || clip.parts.length === 0) throw new Error("clip.parts に切る部品名の配列を指定する");
  if (typeof clip.height !== "number") throw new Error("clip.height に切る高さ（coords.unit 単位）を指定する");
  return {
    parts: [...clip.parts],
    height: clip.height,
    enabled: clip.enabled ?? true,
    label: clip.label ?? `${clip.height}${coords.unit} でカット`,
  };
}

export function lengthToMeters(value, unit) {
  return value * UNIT_TO_METERS[unit];
}

// glTF は常に Y が上・メートル。Z が上の座標系（Sculta・CAD など）の (x, y, z) は three.js の (x, z, -y) に当たる。
export function toThreePoint([x, y, z], coords) {
  const s = UNIT_TO_METERS[coords.unit];
  if (coords.up === "z") return [x * s, z * s, 0 - y * s];
  return [x * s, y * s, z * s];
}

export function defaultViews(box) {
  const center = box.min.map((min, i) => (min + box.max[i]) / 2);
  const radius = Math.max(...box.max.map((max, i) => max - box.min[i]));
  const [cx, cy, cz] = center;
  return {
    iso: { label: "俯瞰", position: [cx + radius * 1.1, cy + radius * 1.0, cz + radius * 1.1], target: center },
    // OrbitControls は真上ちょうどだと向きが定まらないため、わずかに手前へずらす
    top: { label: "真上", position: [cx, cy + radius * 2.0, cz + radius * 0.001], target: center },
    front: { label: "正面", position: [cx, cy + radius * 0.3, cz + radius * 1.8], target: center },
  };
}

export function formatDimensions([width, height, depth], unit) {
  const toUnit = (meters) => Math.round(meters / UNIT_TO_METERS[unit]);
  return `幅 ${toUnit(width)} × 奥行 ${toUnit(depth)} × 高さ ${toUnit(height)} ${unit}`;
}

export function isPickable(name, pick) {
  if (pick.include && !pick.include.includes(name)) return false;
  if (pick.exclude?.includes(name)) return false;
  return true;
}

async function loadThree() {
  const [THREE, { OrbitControls }, { GLTFLoader }] = await Promise.all([
    import("three"),
    import("three/addons/controls/OrbitControls.js"),
    import("three/addons/loaders/GLTFLoader.js"),
  ]);
  return { THREE, OrbitControls, GLTFLoader };
}

async function readSource(source) {
  if (typeof source === "string") {
    const response = await fetch(source);
    if (!response.ok) throw new Error(`${source} を取得できない: HTTP ${response.status}`);
    return response.arrayBuffer();
  }
  if (source instanceof ArrayBuffer) return source;
  if (ArrayBuffer.isView(source)) return source.buffer.slice(source.byteOffset, source.byteOffset + source.byteLength);
  if (source && typeof source.base64 === "string") return Uint8Array.from(atob(source.base64), (c) => c.charCodeAt(0)).buffer;
  throw new Error("source には URL・ArrayBuffer・Uint8Array・{ base64 } のどれかを渡す");
}

function injectStyle() {
  if (document.getElementById(STYLE_ELEMENT_ID)) return;
  const style = document.createElement("style");
  style.id = STYLE_ELEMENT_ID;
  // 色は利用側のページに合わせられるよう CSS 変数で受ける（Moshi のテーマ変数もそのまま効く）
  style.textContent = `
glb-viewer{display:block}
.glbv{min-width:0;font-family:inherit;color:var(--glbv-fg,var(--foreground,inherit))}
.glbv-bar{display:flex;flex-wrap:wrap;gap:6px;margin:0 0 8px}
.glbv-bar button{font:inherit;font-size:13px;padding:5px 10px;border-radius:6px;cursor:pointer;color:inherit;
  background:transparent;border:1px solid var(--glbv-border,var(--border,#ccc))}
.glbv-bar button.glbv-on{background:var(--glbv-accent,var(--primary,#2563eb));color:var(--glbv-accent-fg,#fff);border-color:transparent}
.glbv-sep{width:1px;background:var(--glbv-border,var(--border,#ccc));margin:0 4px}
.glbv-stage{position:relative;width:100%;overflow:hidden;touch-action:none;border-radius:8px;
  border:1px solid var(--glbv-border,var(--border,#ddd));background:var(--glbv-bg,#f4f5f7)}
.glbv-stage canvas{display:block;position:absolute;inset:0}
.glbv-info{font-size:13px;margin-top:6px;min-height:1.4em;color:var(--glbv-muted,var(--muted-foreground,#666))}
.glbv-info b{color:var(--glbv-fg,var(--foreground,inherit))}`;
  document.head.append(style);
}

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text) node.textContent = text;
  return node;
}

export async function mountGlbViewer(container, options = {}) {
  const config = resolveConfig(options.config);
  const [{ THREE, OrbitControls, GLTFLoader }, buffer] = await Promise.all([
    options.three ? Promise.resolve(options.three) : loadThree(),
    readSource(options.source),
  ]);
  const gltf = await new GLTFLoader().parseAsync(buffer, "");

  injectStyle();
  const root = el("div", "glbv");
  const bar = el("div", "glbv-bar");
  const stage = el("div", "glbv-stage");
  const info = el("div", "glbv-info", DEFAULT_HINT);
  stage.style.height = config.height;
  if (config.toolbar) root.append(bar);
  root.append(stage);
  if (config.info) root.append(info);
  container.append(root);

  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
  renderer.setPixelRatio(Math.min(globalThis.devicePixelRatio ?? 1, 2));
  renderer.localClippingEnabled = true;
  renderer.shadowMap.enabled = config.shadows;
  stage.append(renderer.domElement);

  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(50, 1, 0.01, 1000);
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.enableDamping = true;
  scene.add(gltf.scene);

  const bbox = new THREE.Box3().setFromObject(gltf.scene);
  const center = bbox.getCenter(new THREE.Vector3());
  const radius = Math.max(...bbox.getSize(new THREE.Vector3()).toArray());
  camera.far = radius * 50;

  scene.add(new THREE.HemisphereLight(0xffffff, 0x8a7a66, 1.6));
  const sun = new THREE.DirectionalLight(0xfff4e0, 2.2);
  sun.position.set(center.x + radius, center.y + radius * 1.5, center.z + radius * 0.8);
  sun.target.position.copy(center);
  if (config.shadows) {
    sun.castShadow = true;
    sun.shadow.mapSize.set(2048, 2048);
    Object.assign(sun.shadow.camera, { left: -radius, right: radius, top: radius, bottom: -radius, far: radius * 5 });
    // bias なしだと面に縞模様（shadow acne）が出るため、法線方向に少しずらす
    sun.shadow.bias = -0.0004;
    sun.shadow.normalBias = radius * 0.005;
  }
  scene.add(sun, sun.target);

  const parts = new Map();
  gltf.scene.traverse((object) => {
    if (!object.isMesh) return;
    object.castShadow = config.shadows;
    object.receiveShadow = config.shadows;
    const name = object.name || object.parent?.name || `mesh-${parts.size}`;
    parts.set(name, [...(parts.get(name) ?? []), object]);
  });

  const clipPlane = new THREE.Plane(new THREE.Vector3(0, -1, 0), 0);
  const clipMeshes = (config.clip?.parts ?? []).flatMap((name) => parts.get(name) ?? []);
  for (const mesh of clipMeshes) {
    mesh.material = mesh.material.clone();
    mesh.material.side = THREE.DoubleSide;
  }

  const views = config.views
    ? Object.fromEntries(
        Object.entries(config.views).map(([name, v]) => [
          name,
          {
            label: v.label ?? name,
            position: toThreePoint(v.position, config.coords),
            target: toThreePoint(v.target, config.coords),
            clip: v.clip,
          },
        ]),
      )
    : defaultViews({ min: bbox.min.toArray(), max: bbox.max.toArray() });

  const viewButtons = new Map();
  for (const [name, view] of Object.entries(views)) {
    const button = el("button", "", view.label);
    button.type = "button";
    button.onclick = () => controller.setView(name);
    viewButtons.set(name, button);
    bar.append(button);
  }
  let clipButton = null;
  if (config.clip) {
    bar.append(el("span", "glbv-sep"));
    clipButton = el("button", "", config.clip.label);
    clipButton.type = "button";
    clipButton.onclick = () => controller.setClip(!clipState.enabled);
    bar.append(clipButton);
  }

  const clipState = { enabled: false, height: config.clip?.height ?? 0 };
  let selection = null;
  const selectionBox = new THREE.Box3Helper(new THREE.Box3(), 0x2563eb);
  selectionBox.visible = false;
  scene.add(selectionBox);

  const controller = {
    config,
    parts: [...parts.keys()],
    views: Object.keys(views),
    setView(name) {
      const view = views[name];
      if (!view) throw new Error(`視点 ${name} は無い。使えるのは: ${Object.keys(views).join(", ")}`);
      camera.position.set(...view.position);
      controls.target.set(...view.target);
      controls.update();
      for (const [key, button] of viewButtons) button.classList.toggle("glbv-on", key === name);
      if (typeof view.clip === "boolean" && config.clip) controller.setClip(view.clip);
    },
    setClip(enabled, height = clipState.height) {
      clipState.enabled = enabled;
      clipState.height = height;
      clipPlane.constant = lengthToMeters(height, config.coords.unit);
      for (const mesh of clipMeshes) mesh.material.clippingPlanes = enabled ? [clipPlane] : [];
      clipButton?.classList.toggle("glbv-on", enabled);
    },
    select(name) {
      selection = name && parts.has(name) ? name : null;
      if (!selection) {
        selectionBox.visible = false;
        if (config.info) info.textContent = DEFAULT_HINT;
        return null;
      }
      const box = new THREE.Box3();
      for (const mesh of parts.get(selection)) box.expandByObject(mesh);
      selectionBox.box.copy(box);
      selectionBox.visible = true;
      const detail = {
        name: selection,
        label: config.labels[selection] ?? selection,
        sizeMeters: box.getSize(new THREE.Vector3()).toArray(),
      };
      detail.dimensions = formatDimensions(detail.sizeMeters, config.displayUnit);
      if (config.info) info.replaceChildren(el("b", "", detail.label), `　${detail.dimensions}`);
      container.dispatchEvent(new CustomEvent("glb-select", { detail, bubbles: true }));
      options.onSelect?.(detail);
      return detail;
    },
    setVisible(name, visible) {
      for (const mesh of parts.get(name) ?? []) mesh.visible = visible;
    },
    three: { THREE, scene, camera, renderer, controls, gltf },
    dispose() {
      renderer.setAnimationLoop(null);
      resizeObserver.disconnect();
      controls.dispose();
      renderer.dispose();
      root.remove();
    },
  };

  const raycaster = new THREE.Raycaster();
  const pointer = new THREE.Vector2();
  let downAt = null;
  renderer.domElement.addEventListener("pointerdown", (e) => (downAt = [e.clientX, e.clientY]));
  renderer.domElement.addEventListener("pointerup", (e) => {
    // 視点を回すドラッグと、部品を選ぶタップを、指が動いた距離で区別する
    if (!downAt || Math.hypot(e.clientX - downAt[0], e.clientY - downAt[1]) > TAP_MAX_MOVE_PX) return;
    const rect = renderer.domElement.getBoundingClientRect();
    pointer.set(((e.clientX - rect.left) / rect.width) * 2 - 1, -((e.clientY - rect.top) / rect.height) * 2 + 1);
    raycaster.setFromCamera(pointer, camera);
    const candidates = [...parts].filter(([name]) => isPickable(name, config.pick)).flatMap(([, meshes]) => meshes);
    const hit = raycaster.intersectObjects(candidates, false).find((h) => !isClippedAway(h.point));
    controller.select(hit ? nameOf(hit.object) : null);
  });
  const isClippedAway = (point) => clipState.enabled && clipMeshes.length > 0 && clipPlane.distanceToPoint(point) < 0;
  const nameOf = (mesh) => [...parts].find(([, meshes]) => meshes.includes(mesh))?.[0] ?? null;

  // canvas は position:absolute でレイアウトに加わらないので、ここで大きさを変えても stage の大きさは変わらない。
  // 同じ大きさでの setSize は描画を消すだけなので飛ばす。
  const resize = () => {
    const width = stage.clientWidth;
    const height = stage.clientHeight;
    if (width === 0 || height === 0) return;
    if (width === renderer.domElement.clientWidth && height === renderer.domElement.clientHeight) return;
    renderer.setSize(width, height);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
  };
  const resizeObserver = new ResizeObserver(resize);
  resizeObserver.observe(stage);
  resize();

  if (config.clip) controller.setClip(config.clip.enabled);
  controller.setView(config.initialView ?? controller.views[0]);
  renderer.setAnimationLoop(() => {
    controls.update();
    renderer.render(scene, camera);
  });
  return controller;
}

function readElementConfig(element) {
  const attribute = element.getAttribute("config");
  if (attribute) return JSON.parse(attribute);
  const script = element.querySelector('script[type="application/json"]');
  return script ? JSON.parse(script.textContent) : {};
}

export function defineGlbViewerElement(tagName = "glb-viewer", three) {
  const existing = customElements.get(tagName);
  if (existing) return existing;
  class GlbViewerElement extends HTMLElement {
    async connectedCallback() {
      if (this.controller || this.mounting) return;
      this.mounting = true;
      try {
        this.controller = await mountGlbViewer(this, { source: this.getAttribute("src"), config: readElementConfig(this), three });
        this.dispatchEvent(new CustomEvent("glb-ready", { detail: this.controller, bubbles: true }));
      } catch (error) {
        this.append(el("p", "glbv-info", `読み込みに失敗: ${error.message}`));
        this.dispatchEvent(new CustomEvent("glb-error", { detail: error, bubbles: true }));
      } finally {
        this.mounting = false;
      }
    }
    disconnectedCallback() {
      this.controller?.dispose();
      this.controller = null;
    }
  }
  customElements.define(tagName, GlbViewerElement);
  return GlbViewerElement;
}
