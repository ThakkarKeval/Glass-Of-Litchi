# Architecture & Rendering Pipeline

## 1. Core Glass Model (`LitchiGlass` & `LitchiFlavour`)
`LitchiGlass` is the foundational container widget used directly or wrapped by all higher-level components (`LitchiCard`, `LitchiButton`, `LitchiChip`, `LitchiSegmentedControl`, `LitchiTextField`, `LitchiDialog`, `LitchiTabBar`).

### Figma 7-Parameter Mapping (`.fromFigma`)
All primary glass components support `.fromFigma(...)` factory constructors and parameter overrides:
- `lightAngle` (`0°`–`360°`, default `135.0`): Primary key light direction using CSS linear gradient convention via `alignmentPairFromDegrees` (`135°` = top-left to bottom-right).
- `lightPercent` (`0%`–`100%`, default `75.0`): Specular peak brightness along the rim.
- `refraction` (`0%`–`100%`, default `20.0`): Inner optical bevel bending index.
- `depth` (`0`–`50` px, default `8.0`): 3D slab thickness and elevation shadow depth.
- `dispersion` (`0%`–`100%`, default `20.0`): Chromatic aberration / prismatic cyan-white-rose rim fringing (`createSpecularBorderGradient`).
- `frost` (`0%`–`100%`, default `25.0`): Matte blur diffusion / surface roughness (maps to Gaussian `blurSigma` unless `blur` is explicitly overridden).
- `splay` (`0%`–`100%`, default `40.0`): Angular spread of the specular highlight arc along the border stops.
- Additional optical controls:
  - `noise` (`0%`–`100%`): Micro-surface roughness / anti-banding film grain (rendered in GLSL shader or `_LitchiNoisePainter` canvas fallback).
  - `vibrancy` (`double`, `1.0` = neutral, `1.05`–`1.40` in presets): Rec. 709 color saturation boost matrix (`createVibrancyMatrix`) composed with backdrop filtering so colorful backgrounds stay vivid behind blur.
  - `cornerSmoothing` (`0.0`–`1.0`, default `0.6`): Apple iOS/visionOS G2 continuous squircle curvature.

## 2. Local Refraction Default vs. GPU Fragment Shader
- **`shaderRefraction` defaults to `false`** across all glass widgets, aligning with Apple `UIVisualEffectView` / visionOS local refraction principles.
  - By default, glass uses native hardware Gaussian blur (`ImageFilter.blur`) + vibrancy color matrix + `SquircleClipper` + multi-stop specular rim painting (`_LitchiBorderPainter`). This avoids cross-card background bleed and scroll translation artifacts in `ListView`/`CustomScrollView`.
  - When `shaderRefraction: true` is opted in (recommended for standalone hero panels), `LitchiShaderPipeline.instance.createRefractionFilter(...)` composes `ImageFilter.shader` (`inner`) with `baseBlur` (`outer`) via `ImageFilter.compose`.
- **Fallback behavior:**
  - If `enableBlur == false` or `LitchiScope.effectiveLiteMode == true`, widgets skip expensive per-item `BackdropFilter` `saveLayer` passes and fall back to translucent/crystal styling (`LitchiFlavour.fallbackColor` when blur is disabled).
  - If shader loading fails (e.g., Skia without runtime effect support, Web HTML renderer, or headless test runners), `LitchiShaderPipeline` gracefully falls back to Gaussian blur and `_LitchiNoisePainter`.

## 3. GPU Fragment Shader (`shaders/refraction.frag` & `LitchiShaderPipeline`)
- **Language:** GLSL `#version 460 core` with `#include <flutter/runtime_effect.glsl>`.
- **Uniform Layout:**
  - Slots `0–1`: `uSize` (`vec2`, populated automatically by Flutter's `ImageFilter.shader`).
  - Slot `2`: `uRefraction` (`0.0`–`1.0`) — Snell's law refraction along rounded-box SDF bevel (`ior = 1.0 + 0.5 * uRefraction`), clamped to a subtle local optical rim (`±3.0` px).
  - Slot `3`: `uDispersion` (`0.0`–`1.0`) — Wavelength-separated RGB texture UV sampling (`uvR`, `uvG`, `uvB`).
  - Slot `4`: `uBevelWidth` (`4.0`–`80.0` px, default `20.0`).
  - Slot `5`: `uLightAngle` (radians).
  - Slot `6`: `uSpecular` (`0.0`–`1.0`) — Schlick-weighted Fresnel specular caustic glint + bounce rim.
  - Slot `7`: `uCornerRadius` (`0.0`–`120.0` px).
  - Slot `8`: `uMagnification` (`1.0`–`1.15`).
  - Slot `9`: `uNoise` (`0.0`–`1.0`) — Procedural screen-space film grain.
- **OpenGL ES Handling:** Uses `#ifdef IMPELLER_TARGET_OPENGLES` to flip `uvR.y`, `uvG.y`, `uvB.y` and clamps UVs to texel centers (`inset = min(0.5 / uSize, 0.5)`). Outputs premultiplied-alpha-safe RGB clamped to `[0, a]`.
- **Loading & Warmup (`LitchiShaderPipeline`):**
  - Singleton `LitchiShaderPipeline.instance` attempts asset paths `'packages/glass_of_litchi/shaders/refraction.frag'` then `'shaders/refraction.frag'`.
  - Deduplicates concurrent `ensureLoaded()` calls via `_loadFuture`.
  - Calls `_warmup(program)` drawing a 2×2 offscreen picture with `toImageSync(2, 2)` to compile the GPU Pipeline State Object (PSO) ahead of frame 0.
  - Exposed publicly as `LitchiGlass.precacheShaders()`.

## 4. Apple / Figma Squircle Geometry (`lib/src/squircle.dart`)
- `SquirclePath.create(rect:, borderRadius:, smoothing:)` implements Figma's 3-segment piecewise corner geometry (entry cubic Bézier -> central circular arc -> exit cubic Bézier).
- `smoothing = 0.0` produces a standard `RRect`; `0.6` matches iOS/visionOS G2 continuous curvature; `1.0` collapses the circular arc to a pure continuous Bézier curve.
- Guards empty/zero-dimension rects (`width <= 0.0 || height <= 0.0` returns empty `Path()`).
- Memoized in a bounded `_cache` (`_maxCacheEntries = 128`) using oldest-entry eviction so animating widgets (like sliding tab pills) do not thrash unrelated cached shapes.

## 5. Scene Coordination (`LitchiScope`)
- `LitchiScope` (`InheritedWidget`) propagates ambient `lightAngle`, `lightPercent`, `dispersion`, `noise`, `vibrancy`, `cornerSmoothing` (default `0.6`), `shaderRefraction`, and `liteMode` (supersedes deprecated `batchBlur`).
- Setting `liteMode: true` around scrolling feeds eliminates redundant per-card `BackdropFilter` `saveLayer` GPU passes while preserving specular rims, refraction bevels, and squircle clipping.
- `LitchiGlass.groupBackdrop` (default `false`) optionally opts blur-only glass into the nearest `BackdropGroup` for non-overlapping peers.
