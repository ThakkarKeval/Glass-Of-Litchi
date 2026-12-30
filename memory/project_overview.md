# Project Overview

## Summary
- **Package Name:** `glass_of_litchi`
- **Version:** `0.0.4`
- **Description:** A dewy, organic glassmorphism and liquid glass UI kit for Flutter featuring fruit-toned presets, tactile specular highlights, Apple-style continuous squircle curvature, and zero-setup components.
- **License:** MIT (`Copyright (c) 2026 Cavern Labs`) — see `LICENSE`.
- **Repository / Homepage / Issues:** `https://github.com/ThakkarKeval/Glass-Of-Litchi`
- **Topics:** `glassmorphism`, `ui`, `design-system`, `blur`, `liquid-glass`

## Directory Structure

```text
glass_of_litchi/
├── lib/
│   ├── glass_of_litchi.dart            # Public library barrel export
│   └── src/
│       ├── flavour.dart                # LitchiFlavour presets, Figma mapping, specular gradients, vibrancy matrix
│       ├── litchi_glass.dart           # Core LitchiGlass primitive & noise/border custom painters
│       ├── litchi_card.dart            # LitchiCard with touch-flex spring physics & cursor hover shimmer
│       ├── litchi_button.dart          # LitchiButton with haptics & spring press animation
│       ├── litchi_chip.dart            # LitchiChip tag/filter pill with selected flavour transition
│       ├── litchi_segmented_control.dart # LitchiSegmentedControl & LitchiSegment sliding pill switcher
│       ├── litchi_text_field.dart      # LitchiTextField with glowing specular focus rim
│       ├── litchi_dialog.dart          # LitchiDialog, showLitchiDialog, showLitchiModalBottomSheet
│       ├── litchi_tab_bar.dart         # LitchiTabBar & LitchiTabItem floating navigation bar
│       ├── litchi_scope.dart           # LitchiScope InheritedWidget for scene lighting & liteMode
│       ├── litchi_shader.dart          # LitchiShaderPipeline singleton & PSO warmup
│       └── squircle.dart               # SquirclePath, SquircleClipper (Apple/Figma G2 continuous corners)
├── shaders/
│   └── refraction.frag                 # GLSL 460 fragment shader for optical refraction, dispersion, & grain
├── test/
│   └── glass_of_litchi_test.dart       # Unit & widget tests covering presets, shaders, squircles, & widgets
├── example/
│   ├── lib/
│   │   ├── main.dart                   # Demo app (GlassOfLitchiDemoApp, MainTabScreen, LitchiShowcaseScreen)
│   │   ├── glass_list_screen.dart      # GlassListScreen showcasing cards, chips, controls, audio player
│   │   └── color_dots_background.dart  # StarrySkyBackground painter (aliases: AmbientMeshBackground, ColorDotsBackground)
│   ├── test/widget_test.dart           # Example app integration/widget smoke test
│   ├── android/                        # Android Gradle wrapper & Kotlin DSL project
│   └── ios/                            # iOS Runner Xcode project
├── doc/                                # Generated Dartdoc HTML (`doc/api/`) & README showcase images
├── memory/                             # Project memory & architecture reference docs
├── pubspec.yaml                        # Library manifest (registers shaders/refraction.frag)
├── analysis_options.yaml               # Uses package:flutter_lints/flutter.yaml + public_member_api_docs
├── CHANGELOG.md                        # Release history (0.0.1 -> 0.0.4)
└── README.md                           # User-facing documentation & code samples
```

## Example App Entry Points
- `example/lib/main.dart` initializes `WidgetsFlutterBinding.ensureInitialized()`, awaits `LitchiGlass.precacheShaders()`, and runs `GlassOfLitchiDemoApp`.
- Uses `NoBounceScrollBehavior` (`ClampingScrollPhysics` with overscroll indicator suppressed) to prevent backdrop filter flicker during overscroll.
- `MainTabScreen` switches via `LitchiTabBar` between:
  - Tab 0: `LitchiShowcaseScreen` (`Figma Inspector`) — interactive slider playground for Figma glass parameters.
  - Tab 1 (default): `GlassListScreen` (`Glass List`) — scrollable menu/cards/chips/segmented control/search showcase over `StarrySkyBackground`.
