import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'flavour.dart';
import 'litchi_scope.dart';
import 'litchi_shader.dart';
import 'squircle.dart';

/// The core primitive widget for the **Glass of Litchi** UI design system.
///
/// Supports direct 1:1 mapping with Figma Glass effect parameters:
/// - [lightAngle]: Direction of incident light (0° to 360°)
/// - [lightPercent]: Specular peak brightness (0% to 100%)
/// - [refraction]: Optical inner bevel index (0% to 100%)
/// - [depth]: 3D slab thickness and elevation shadow (0 to 50 px)
/// - [dispersion]: Chromatic aberration / rainbow prismatic rim (0% to 100%)
/// - [frost]: Matte blur diffusion / roughness (0% to 100%)
/// - [splay]: Specular highlight spread along the rim (0% to 100%)
/// - [cornerSmoothing]: Apple iOS/visionOS continuous squircle curvature (0.0 to 1.0, default: 0.6)
class LitchiGlass extends StatelessWidget {
  /// Creates a dewy glass container widget.
  const LitchiGlass({
    super.key,
    required this.child,
    this.flavour = LitchiFlavour.dewy,
    this.borderRadius = const BorderRadius.all(Radius.circular(24.0)),
    this.cornerSmoothing = 0.6,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.blur,
    this.tint,
    this.lightAngle,
    this.lightPercent,
    this.refraction,
    this.depth,
    this.dispersion,
    this.frost,
    this.splay,
    this.noise,
    this.vibrancy,
    this.borderGradient,
    this.borderWidth,
    this.specularOpacity,
    this.secondarySpecularOpacity,
    this.enableBlur = true,
    this.shaderRefraction = false,
    this.groupBackdrop = false,
    this.clipBehavior = Clip.antiAlias,
  });

  /// Factory constructor to instantiate directly from Figma Glass effect properties.
  factory LitchiGlass.fromFigma({
    Key? key,
    required Widget child,
    double lightAngle = 135.0,
    double lightPercent = 75.0,
    double refraction = 20.0,
    double depth = 8.0,
    double dispersion = 20.0,
    double frost = 25.0,
    double splay = 40.0,
    double noise = 0.0,
    double vibrancy = 1.0,
    double cornerSmoothing = 0.6,
    Color tintColor = const Color(0x1AFFFFFF),
    BorderRadiusGeometry borderRadius = const BorderRadius.all(
      Radius.circular(24.0),
    ),
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double borderWidth = 1.2,
    bool enableBlur = true,
    bool shaderRefraction = false,
    bool groupBackdrop = false,
  }) {
    return LitchiGlass(
      key: key,
      borderRadius: borderRadius,
      cornerSmoothing: cornerSmoothing,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      lightAngle: lightAngle,
      lightPercent: lightPercent,
      refraction: refraction,
      depth: depth,
      dispersion: dispersion,
      frost: frost,
      splay: splay,
      noise: noise,
      vibrancy: vibrancy,
      tint: tintColor,
      borderWidth: borderWidth,
      enableBlur: enableBlur,
      shaderRefraction: shaderRefraction,
      groupBackdrop: groupBackdrop,
      child: child,
    );
  }

  /// Pre-caches and compiles the GPU fragment shader for zero-delay optical refraction.
  static Future<bool> precacheShaders() =>
      LitchiShaderPipeline.instance.ensureLoaded();

  /// The widget positioned inside the glass container.
  final Widget child;

  /// The aesthetic preset defining blur, tint, and specular highlights.
  final LitchiFlavour flavour;

  /// Corner radius of the glass panel. Defaults to 24px rounded corners.
  final BorderRadiusGeometry borderRadius;

  /// Apple continuous curvature (squircle) smoothing factor (0.0 = standard RRect, 0.6 = iOS G2 continuity, 1.0 = superellipse).
  final double? cornerSmoothing;

  /// Optional fixed width for the glass panel.
  final double? width;

  /// Optional fixed height for the glass panel.
  final double? height;

  /// Inner padding around the [child].
  final EdgeInsetsGeometry? padding;

  /// Outer margin surrounding the glass panel.
  final EdgeInsetsGeometry? margin;

  /// Optional override for the blur sigma in pixels (if set, overrides [frost]).
  final double? blur;

  /// Optional override for the tint color specified in [flavour].
  final Color? tint;

  /// Direction of primary key light in degrees (0° to 360°, default: 135.0).
  final double? lightAngle;

  /// Specular peak brightness percentage (0% to 100%).
  final double? lightPercent;

  /// Optical bending index at the rim (0% to 100%).
  final double? refraction;

  /// 3D slab thickness and elevation depth (0 to 50 px).
  final double? depth;

  /// Chromatic aberration / rainbow prismatic rim intensity (0% to 100%).
  final double? dispersion;

  /// Matte diffusion / surface roughness (0% to 100%).
  final double? frost;

  /// Angular spread of the specular highlight along the perimeter (0% to 100%).
  final double? splay;

  /// Optional override for the micro-surface roughness / film grain noise (0% to 100%).
  final double? noise;

  /// Optional override for background saturation vibrancy boost multiplier (e.g. 1.0 to 1.5).
  final double? vibrancy;

  /// Optional override for the border rim gradient.
  final Gradient? borderGradient;

  /// Optional override for the rim border thickness.
  final double? borderWidth;

  /// Optional override for the primary specular highlight opacity at the incident rim.
  final double? specularOpacity;

  /// Optional override for the secondary bounce specular highlight opacity.
  final double? secondarySpecularOpacity;

  /// Whether backdrop blur is active. If set to `false`, a graceful opaque
  /// [LitchiFlavour.fallbackColor] is used instead to guarantee maximum FPS.
  final bool enableBlur;

  /// Whether GPU fragment shader optical refraction and dispersion are enabled.
  ///
  /// Defaults to `false`. By default, following Apple's glass design principle,
  /// the glass refracts and diffuses whatever content is directly underneath
  /// itself using hardware Gaussian blur, avoiding full-screen distortion,
  /// background sampling bleed-through, or scroll translation artifacts.
  /// Set to `true` for standalone hero cards where Impeller fragment shader
  /// chromatic aberration is explicitly desired.
  final bool shaderRefraction;

  /// Opts blur-only glass into the nearest [BackdropGroup].
  /// Use only for non-overlapping peers; nested glass should remain ungrouped.
  /// Ignored while shader refraction is enabled.
  final bool groupBackdrop;

  /// The clipping behavior applied to the child and background layers.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final scope = LitchiScope.maybeOf(context);

    final effectiveShaderRefraction =
        shaderRefraction && (scope?.shaderRefraction ?? true);

    if (effectiveShaderRefraction &&
        !LitchiShaderPipeline.instance.isReady &&
        !LitchiShaderPipeline.instance.hasFailed) {
      LitchiShaderPipeline.instance.ensureLoaded();
    }

    final effectiveFrost = frost ?? flavour.frost;
    final effectiveBlur =
        blur ??
        (frost != null ? (effectiveFrost / 100.0 * 40.0) : flavour.blurSigma);
    final effectiveTint = tint ?? flavour.tintColor;
    final effectiveAngle =
        lightAngle ?? scope?.lightAngle ?? flavour.lightAngle;
    final effectiveLightPct =
        lightPercent ?? scope?.lightPercent ?? flavour.lightPercent;
    final effectiveRefraction = refraction ?? flavour.refraction;
    final effectiveDepth = depth ?? flavour.depth;
    final effectiveDispersion =
        dispersion ?? scope?.dispersion ?? flavour.dispersion;
    final effectiveSplay = splay ?? flavour.splay;
    final effectiveNoise = (noise ?? scope?.noise ?? flavour.noise).clamp(
      0.0,
      100.0,
    );
    final effectiveVibrancy = vibrancy ?? scope?.vibrancy ?? flavour.vibrancy;
    final effectiveBorderWidth = borderWidth ?? flavour.borderWidth;
    final effectiveSmoothing =
        (cornerSmoothing ?? scope?.cornerSmoothing ?? 0.6).clamp(0.0, 1.0);

    // If scoped liteMode is active, child bypasses individual BackdropFilter to save GPU fill rate
    final effectiveEnableBlur = (scope?.effectiveLiteMode == true)
        ? false
        : enableBlur;

    final effectiveSpecular =
        specularOpacity ??
        (lightPercent != null
            ? (effectiveLightPct / 100.0).clamp(0.0, 1.0)
            : flavour.specularOpacity);

    final effectiveSecSpecular =
        secondarySpecularOpacity ??
        (lightPercent != null
            ? (effectiveSpecular * 0.48).clamp(0.0, 1.0)
            : flavour.secondarySpecularOpacity);

    // Resolve border gradient: if custom gradient or figma options set, resolve dynamically
    final Gradient? effectiveBorderGradient;
    if (borderGradient != null) {
      effectiveBorderGradient = borderGradient;
    } else if (lightAngle != null ||
        lightPercent != null ||
        dispersion != null ||
        splay != null ||
        scope?.lightAngle != null ||
        scope?.dispersion != null) {
      effectiveBorderGradient = createSpecularBorderGradient(
        angle: effectiveAngle,
        lightPercent: effectiveLightPct,
        dispersion: effectiveDispersion,
        splay: effectiveSplay,
        primaryOpacity: effectiveSpecular,
        secondaryOpacity: effectiveSecSpecular,
      );
    } else {
      effectiveBorderGradient = flavour.resolveBorderGradient(
        angle: effectiveAngle,
        lightPct: effectiveLightPct,
        disp: effectiveDispersion,
        sply: effectiveSplay,
      );
    }

    final resolvedRadius = borderRadius.resolve(Directionality.of(context));

    // The refraction shader's rounded-box SDF takes a single uniform corner
    // radius; average the four resolved corners so asymmetric BorderRadius
    // values still produce a reasonable bevel instead of only honoring
    // topLeft and visibly mismatching the other corners.
    final effectiveShaderCornerRadius =
        (resolvedRadius.topLeft.x +
            resolvedRadius.topRight.x +
            resolvedRadius.bottomRight.x +
            resolvedRadius.bottomLeft.x) /
        4.0;

    Widget content = Container(
      width: width,
      height: height,
      padding: padding,
      child: Material(type: MaterialType.transparency, child: child),
    );

    // Apply inner ambient specular sheen aligned with the light angle
    if (flavour.innerSheen && effectiveSpecular > 0.0) {
      final (sheenBegin, sheenEnd) = alignmentPairFromDegrees(effectiveAngle);
      final sheenWidget = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: effectiveSmoothing == 0.0 ? borderRadius : null,
          gradient: LinearGradient(
            begin: sheenBegin,
            end: sheenEnd,
            stops: const [0.0, 0.45],
            colors: [
              Colors.white.withValues(
                alpha: (effectiveSpecular * 0.09).clamp(0.0, 1.0),
              ),
              Colors.transparent,
            ],
          ),
        ),
      );

      content = Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: effectiveSmoothing > 0.0
                  ? ClipPath(
                      clipper: SquircleClipper(
                        borderRadius: resolvedRadius,
                        smoothing: effectiveSmoothing,
                      ),
                      child: sheenWidget,
                    )
                  : sheenWidget,
            ),
          ),
          content,
        ],
      );
    }

    Widget glassPanel;

    if (effectiveEnableBlur &&
        (effectiveBlur > 0.0 ||
            effectiveShaderRefraction ||
            (effectiveVibrancy != 1.0 && effectiveVibrancy > 0.0))) {
      final blurWidget = ValueListenableBuilder<FragmentProgram?>(
        valueListenable: LitchiShaderPipeline.instance.programNotifier,
        builder: (context, program, _) {
          ImageFilter? filter;
          if (effectiveBlur > 0.0) {
            filter = ImageFilter.blur(
              sigmaX: effectiveBlur,
              sigmaY: effectiveBlur,
            );
          }

          if (effectiveVibrancy != 1.0 && effectiveVibrancy > 0.0) {
            final vibrancyFilter = ColorFilter.matrix(
              createVibrancyMatrix(effectiveVibrancy),
            );
            if (filter != null) {
              filter = ImageFilter.compose(
                outer: filter,
                inner: vibrancyFilter,
              );
            } else {
              filter = vibrancyFilter;
            }
          }

          if (effectiveShaderRefraction && program != null) {
            final shaderFilter = LitchiShaderPipeline.instance
                .createRefractionFilter(
                  baseBlur: filter,
                  refraction: (effectiveRefraction / 100.0).clamp(0.0, 1.0),
                  dispersion: (effectiveDispersion / 100.0).clamp(0.0, 1.0),
                  bevelWidth: (12.0 + (effectiveRefraction / 100.0) * 16.0)
                      .clamp(8.0, 36.0),
                  lightAngle: effectiveAngle,
                  specular: effectiveSpecular,
                  cornerRadius: effectiveShaderCornerRadius,
                  magnification: 1.0,
                  noise: effectiveNoise,
                );
            if (shaderFilter != null) {
              filter = shaderFilter;
            }
          }

          if (filter == null) {
            return Container(color: effectiveTint, child: content);
          }

          return BackdropFilter(
            backdropGroupKey: groupBackdrop && !effectiveShaderRefraction
                ? BackdropGroup.of(context)?.backdropKey
                : null,
            filter: filter,
            child: Container(color: effectiveTint, child: content),
          );
        },
      );

      if (effectiveSmoothing > 0.0) {
        glassPanel = ClipPath(
          clipper: SquircleClipper(
            borderRadius: resolvedRadius,
            smoothing: effectiveSmoothing,
          ),
          clipBehavior: clipBehavior,
          child: blurWidget,
        );
      } else {
        glassPanel = ClipRRect(
          borderRadius: borderRadius,
          clipBehavior: clipBehavior,
          child: blurWidget,
        );
      }
    } else {
      final solidWidget = Container(
        color: (scope?.effectiveLiteMode == true)
            ? effectiveTint
            : flavour.fallbackColor,
        child: content,
      );

      if (effectiveSmoothing > 0.0) {
        glassPanel = ClipPath(
          clipper: SquircleClipper(
            borderRadius: resolvedRadius,
            smoothing: effectiveSmoothing,
          ),
          clipBehavior: clipBehavior,
          child: solidWidget,
        );
      } else {
        glassPanel = ClipRRect(
          borderRadius: borderRadius,
          clipBehavior: clipBehavior,
          child: solidWidget,
        );
      }
    }

    // Outer specular gradient border rim with refraction & depth bevels
    if (effectiveBorderGradient != null && effectiveBorderWidth > 0.0) {
      glassPanel = CustomPaint(
        foregroundPainter: _LitchiBorderPainter(
          borderRadius: resolvedRadius,
          cornerSmoothing: effectiveSmoothing,
          gradient: effectiveBorderGradient,
          strokeWidth: effectiveBorderWidth,
          refraction: effectiveRefraction,
          depth: effectiveDepth,
          lightAngle: effectiveAngle,
          specularOpacity: effectiveSpecular,
        ),
        child: glassPanel,
      );
    }

    // Apply procedural micro-surface noise texture on non-shader fallback
    if (effectiveNoise > 0.0 &&
        (!effectiveShaderRefraction ||
            !LitchiShaderPipeline.instance.isReady)) {
      glassPanel = CustomPaint(
        foregroundPainter: _LitchiNoisePainter(
          noise: effectiveNoise,
          borderRadius: resolvedRadius,
          cornerSmoothing: effectiveSmoothing,
        ),
        child: glassPanel,
      );
    }

    if (margin != null) {
      glassPanel = Padding(padding: margin!, child: glassPanel);
    }

    return glassPanel;
  }
}

/// Custom painter for rendering stochastic frosted surface micro-roughness
/// and anti-banding film grain on non-shader fallback environments.
class _LitchiNoisePainter extends CustomPainter {
  const _LitchiNoisePainter({
    required this.noise,
    required this.borderRadius,
    required this.cornerSmoothing,
  });

  final double noise;
  final BorderRadius borderRadius;
  final double cornerSmoothing;

  @override
  void paint(Canvas canvas, Size size) {
    if (noise <= 0.0) return;
    final rect = Offset.zero & size;
    final path = cornerSmoothing > 0.0
        ? SquirclePath.create(
            rect: rect,
            borderRadius: borderRadius,
            smoothing: cornerSmoothing,
          )
        : (Path()..addRRect(borderRadius.toRRect(rect)));

    canvas.save();
    canvas.clipPath(path);
    final paint = Paint()
      ..color = Colors.white.withValues(
        alpha: (noise / 100.0 * 0.04).clamp(0.0, 0.07),
      );
    final random = math.Random(42);
    final count = ((size.width * size.height) / 80.0)
        .clamp(20.0, 800.0)
        .toInt();
    for (int i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawRect(Rect.fromLTWH(x, y, 1.0, 1.0), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LitchiNoisePainter oldDelegate) {
    return oldDelegate.noise != noise ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.cornerSmoothing != cornerSmoothing;
  }
}

/// Custom painter for seamless, high-fidelity gradient borders incorporating
/// Apple squircle continuous curvature and Figma optical parameters.
class _LitchiBorderPainter extends CustomPainter {
  const _LitchiBorderPainter({
    required this.borderRadius,
    this.cornerSmoothing = 0.6,
    required this.gradient,
    required this.strokeWidth,
    this.refraction = 0.0,
    this.depth = 0.0,
    this.lightAngle = 135.0,
    this.specularOpacity = 0.6,
  });

  final BorderRadius borderRadius;
  final double cornerSmoothing;
  final Gradient gradient;
  final double strokeWidth;
  final double refraction;
  final double depth;
  final double lightAngle;
  final double specularOpacity;

  BorderRadius _deflateRadius(BorderRadius br, double delta) {
    return BorderRadius.only(
      topLeft: Radius.circular(
        (br.topLeft.x - delta).clamp(0.0, double.infinity),
      ),
      topRight: Radius.circular(
        (br.topRight.x - delta).clamp(0.0, double.infinity),
      ),
      bottomRight: Radius.circular(
        (br.bottomRight.x - delta).clamp(0.0, double.infinity),
      ),
      bottomLeft: Radius.circular(
        (br.bottomLeft.x - delta).clamp(0.0, double.infinity),
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (strokeWidth <= 0.0) return;

    final rect = Offset.zero & size;
    final halfStroke = strokeWidth / 2.0;
    final rimRect = rect.deflate(halfStroke);

    // 1. Primary Specular Rim
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = gradient.createShader(rect);

    if (cornerSmoothing > 0.0) {
      final rimPath = SquirclePath.create(
        rect: rimRect,
        borderRadius: _deflateRadius(borderRadius, halfStroke),
        smoothing: cornerSmoothing,
      );
      canvas.drawPath(rimPath, paint);
    } else {
      final rrect = borderRadius.toRRect(rect).deflate(halfStroke);
      canvas.drawRRect(rrect, paint);
    }

    // 2. Refraction Inner Bevel (simulates optical bending & caustic light through glass thickness)
    if (refraction > 0.0) {
      final refractionOffset = strokeWidth + (refraction / 100.0) * 2.0;
      if (rect.width > refractionOffset * 2 &&
          rect.height > refractionOffset * 2) {
        final innerRect = rect.deflate(refractionOffset);
        final (begin, end) = alignmentPairFromDegrees(lightAngle);
        final refractionGradient = LinearGradient(
          begin: begin,
          end: end,
          stops: const [0.0, 0.5, 1.0],
          colors: [
            Colors.white.withValues(
              alpha: (specularOpacity * 0.20 * (refraction / 100.0)).clamp(
                0.0,
                0.25,
              ),
            ),
            Colors.transparent,
            Colors.white.withValues(
              alpha: (specularOpacity * 0.08 * (refraction / 100.0)).clamp(
                0.0,
                0.12,
              ),
            ),
          ],
        );

        final innerPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..shader = refractionGradient.createShader(rect);

        if (cornerSmoothing > 0.0) {
          final innerPath = SquirclePath.create(
            rect: innerRect,
            borderRadius: _deflateRadius(borderRadius, refractionOffset),
            smoothing: cornerSmoothing,
          );
          canvas.drawPath(innerPath, innerPaint);
        } else {
          final innerRRect = borderRadius
              .toRRect(rect)
              .deflate(refractionOffset);
          canvas.drawRRect(innerRRect, innerPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LitchiBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.cornerSmoothing != cornerSmoothing ||
        oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.refraction != refraction ||
        oldDelegate.depth != depth ||
        oldDelegate.lightAngle != lightAngle ||
        oldDelegate.specularOpacity != specularOpacity;
  }
}
