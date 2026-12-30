# Components & Public API

All public symbols are exported from `package:glass_of_litchi/glass_of_litchi.dart` (`lib/glass_of_litchi.dart`).

## Core Primitive & Scope
- **`LitchiGlass`** (`lib/src/litchi_glass.dart`): Base glass surface container.
  - Constructors: `LitchiGlass(...)`, `LitchiGlass.fromFigma(...)`.
  - Static helper: `LitchiGlass.precacheShaders()`.
- **`LitchiScope`** (`lib/src/litchi_scope.dart`): Ambient `InheritedWidget` coordinating scene lighting, `cornerSmoothing`, `vibrancy`, `noise`, `shaderRefraction`, and `liteMode`.
  - Static accessors: `LitchiScope.maybeOf(context)`, `LitchiScope.of(context)`.

## UI Component Suite
- **`LitchiCard`** (`lib/src/litchi_card.dart`): Glass card with optional `onTap`, spring-driven tactile touch-flex physics (`enableInteractiveFeedback`), cursor hover effect (`enableHoverEffect`), and dynamic specular rim tracking (`enableDynamicLight`).
  - Constructors: `LitchiCard(...)`, `LitchiCard.fromFigma(...)`.
- **`LitchiButton`** (`lib/src/litchi_button.dart`): Tactile glass button with spring press scale/sheen, disabled semantics (`onPressed == null`), and optional haptic feedback (`enableHaptics`).
  - Constructors: `LitchiButton(...)`, `LitchiButton.fromFigma(...)`.
- **`LitchiChip`** (`lib/src/litchi_chip.dart`): Interactive tag/filter pill supporting `leading`, `trailing`, `selected` state, `selectedFlavour` transitions, `onSelected`, and `onPressed`.
  - Constructors: `LitchiChip(...)`, `LitchiChip.fromFigma(...)`.
- **`LitchiSegmentedControl<T>` & `LitchiSegment<T>`** (`lib/src/litchi_segmented_control.dart`): Horizontal segmented switcher (`assert(segments.length >= 2)`) with a sliding liquid squircle selection pill, optional segment `icon` and `badgeText`, and haptics.
- **`LitchiTextField`** (`lib/src/litchi_text_field.dart`): Translucent text input with glowing specular focus rim, `focusedFlavour` interpolation, `prefix`, `suffix`, `obscureText`, and standard `TextEditingController` / `FocusNode` support.
  - Constructors: `LitchiTextField(...)`, `LitchiTextField.fromFigma(...)`.
- **`LitchiDialog`, `showLitchiDialog<T>`, `showLitchiModalBottomSheet<T>`** (`lib/src/litchi_dialog.dart`):
  - `LitchiDialog`: Frosted glass dialog with `title`, `content`, `actions`, and `maxWidth` (`400.0`).
  - `showLitchiDialog`: Modal dialog with blurred backdrop scrim (`barrierBlur = 8.0`) and spring scale/fade transition.
  - `showLitchiModalBottomSheet`: Modal bottom sheet with top squircle corners, drag handle, `SafeArea`, and optional blurred scrim (`barrierBlur = 6.0`).
- **`LitchiTabBar` & `LitchiTabItem`** (`lib/src/litchi_tab_bar.dart`): Floating navigation bar (`assert(items.length >= 2)`) with a spring-animated sliding liquid squircle pill, `selectedIcon`, `badgeText`, and safe clamping for out-of-bounds `selectedIndex`.

## Aesthetic Presets (`LitchiFlavour` in `lib/src/flavour.dart`)
`LitchiFlavour` supports `LitchiFlavour.fromFigma(...)`, `copyWith(...)`, `LitchiFlavour.lerp(a, b, t)`, `operator ==`, and `hashCode`.

| Preset | `name` | `blurSigma` | `vibrancy` | `noise` | Character |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `LitchiFlavour.dewy` | `'Dewy'` | `18.0` | `1.15` | `0.0` | Crisp morning dew, high translucency |
| `LitchiFlavour.juicy` | `'Juicy'` | `22.0` | `1.40` | `4.0` | Succulent lychee tint (`0x2BFF537A`) with rose-gold sheen |
| `LitchiFlavour.frosted` | `'Frosted'` | `30.0` | `1.10` | `14.0` | Velvety matte frost with wide splay |
| `LitchiFlavour.crystal` | `'Crystal'` | `10.0` | `1.25` | `0.0` | Ultra-clear high-refraction optical crystal |
| `LitchiFlavour.milkyLitchi` | `'Milky Litchi'` | `26.0` | `1.05` | `6.0` | Creamy dessert undertone for readability |
| `LitchiFlavour.roseTint` | `'Rose Tint'` | `20.0` | `1.30` | `4.0` | Dusky rose petal glass (`0x28E05688`) |
| `LitchiFlavour.goldenCitrus` | `'Golden Citrus'` | `20.0` | `1.35` | `4.0` | Sun-kissed golden citrus glaze (`0x24FFB300`) |
| `LitchiFlavour.liquidMercury` | `'Liquid Mercury'` | `14.0` | `1.15` | `1.0` | Metallic liquid chrome/mercury with high specular peaks |
| `LitchiFlavour.polarIce` | `'Polar Ice'` | `16.0` | `1.40` | `3.0` | Glacial cerulean ice with high chromatic dispersion (`55.0`) |
| `LitchiFlavour.smokedQuartz` | `'Smoked Quartz'` | `28.0` | `1.25` | `8.0` | Deep obsidian & amber-bronze glass for OLED dark modes |

## Geometry, Shader & Color Utilities
- **`SquirclePath`** & **`SquircleClipper`** (`lib/src/squircle.dart`)
- **`LitchiShaderPipeline`** (`lib/src/litchi_shader.dart`)
- **`alignmentPairFromDegrees`**, **`createSpecularBorderGradient`**, **`createVibrancyMatrix`** (`lib/src/flavour.dart`)
