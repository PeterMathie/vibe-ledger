import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import 'tokens.dart';

// Figma GlassSurface 32:205 -> GlassLighting 114:10681 -> GlassCard.
// Directional/environmental controller still requires device validation.
class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.radius = 8,
    this.tint, this.matte = false, this.blur = 2});
  final Widget child;
  final double radius, blur;
  final Color? tint;
  final bool matte;
  @override
  Widget build(BuildContext context) {
    final t = LedgerTokens.of(context);
    final color = t.surface.withOpacity(matte ? .97 : (t.dark ? .65 : .72));
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: matte ? 0 : blur, sigmaY: matte ? 0 : blur),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
          child: child,
        ),
      ),
    );
  }
}

class GlassLighting extends StatelessWidget {
  const GlassLighting({super.key, required this.child, this.tint,
    this.mode = LightingMode.randomised, this.seed = 0, this.radius = 8});
  final Widget child;
  final Color? tint;
  final LightingMode mode;
  final int seed;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final t = LedgerTokens.of(context);
    final c = tint ?? t.secondary;
    final center = mode == LightingMode.fixed ? const Alignment(-.8,-1)
      : Alignment(((seed * 37) % 19 - 9) / 10, -1);
    return Stack(fit: StackFit.passthrough, children: [
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: mode == LightingMode.matte ? null : RadialGradient(
          center: center, radius: 1.6, colors: [
            c.withOpacity(t.dark ? .19 : .12), c.withOpacity(.065), c.withOpacity(0)
          ], stops: const [0,.35,1],
        ),
      )))),
      child,
    ]);
  }
}

class EdgeHighlights extends StatelessWidget {
  const EdgeHighlights({super.key, required this.child, this.tint,
    this.radius = 8});
  final Widget child;
  final Color? tint;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final t = LedgerTokens.of(context);
    return Stack(fit: StackFit.passthrough, children: [
      child,
      Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: (tint ?? t.secondary).withOpacity(.16),width:.5),
      )))),
    ]);
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({super.key,required this.child,this.tint,
    this.lighting = LightingMode.randomised,this.seed=0,this.padding=const EdgeInsets.all(12)});
  final Widget child;
  final Color? tint;
  final LightingMode lighting;
  final int seed;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final t = LedgerTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: (tint ?? t.secondary).withOpacity(.06),blurRadius:8)]),
      child: GlassSurface(matte:lighting==LightingMode.matte,
        child: GlassLighting(tint:tint,mode:lighting,seed:seed,
          child: EdgeHighlights(tint:tint,child:Padding(padding:padding,child:child)))),
    );
  }
}
