import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import '../../domain/allocation.dart';
import 'glass.dart';
import 'tokens.dart';

/// VL / FinancialMetric: reusable label and value, not a financial calculation.
class FinancialMetric extends StatelessWidget {
  const FinancialMetric({super.key,required this.label,required this.value,
    this.inline=false});
  final String label,value;
  final bool inline;
  @override
  Widget build(BuildContext context) {
    final t = LedgerTokens.of(context);
    if (inline) return Row(children:[
      Expanded(child:Text(label,style:TextStyle(color:t.primary,fontSize:14))),
      Flexible(child:Text(value,textAlign:TextAlign.end,
        style:TextStyle(color:t.primary,fontSize:12))),
    ]);
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:TextStyle(color:t.secondary,fontSize:12)),
      Text(value,style:TextStyle(color:t.primary,fontSize:24,fontWeight:FontWeight.w600)),
    ]);
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.fraction,required this.color,
    this.reducedMotion=false});
  final double fraction;
  final Color color;
  final bool reducedMotion;
  @override
  Widget build(BuildContext context) {
    final t=LedgerTokens.of(context);
    final ratio=fraction.isFinite ? fraction.clamp(0.0,1.0).toDouble() : 0.0;
    return SizedBox(height:12,child:ClipRRect(
      borderRadius:BorderRadius.circular(6),
      child:DecoratedBox(
        decoration:BoxDecoration(color:t.surface.withOpacity(.8),
          borderRadius:BorderRadius.circular(6),
          border:Border.all(color:t.secondary.withOpacity(.12),width:.5)),
        child:TweenAnimationBuilder<double>(
          tween:Tween(end:ratio),duration:reducedMotion ? Duration.zero :
            LedgerTokens.motion(context,LedgerTokens.motionProgress),
          builder:(context,v,_)=>Align(alignment:Alignment.centerLeft,
            child:FractionallySizedBox(widthFactor:v,heightFactor:1,
              child:DecoratedBox(decoration:BoxDecoration(
                color:color,borderRadius:BorderRadius.circular(6))))),
        ),
      ),
    ));
  }
}

/// The first track is fixed. Only one additional overflow track is visible.
/// Extra tracks scroll in a separate, clipped 12px-high viewport.
class OverflowTrackViewport extends StatelessWidget {
  const OverflowTrackViewport({super.key,required this.rows,required this.emptyColor});
  final List<Widget> rows;
  final Color emptyColor;
  @override
  Widget build(BuildContext context) => SizedBox(
    key:const ValueKey('overflow-track-viewport'),height:12,
    child:rows.isEmpty ? ProgressBar(fraction:0,color:emptyColor) :
      ListView.separated(
        primary:false,padding:EdgeInsets.zero,clipBehavior:Clip.hardEdge,
        physics:const ClampingScrollPhysics(),
        itemCount:rows.length,itemBuilder:(_,i)=>SizedBox(height:12,child:rows[i]),
        separatorBuilder:(_,__)=>const SizedBox(height:12),
      ),
  );
}

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({super.key,required this.summary,required this.lighting,
    this.reducedMotion=false,this.overflowFractions});
  final AllocationSummary summary;
  final LightingMode lighting;
  final bool reducedMotion;
  /// View-model supplied additional rows; default to synthetic preview ratio.
  final List<double>? overflowFractions;
  @override
  Widget build(BuildContext context) {
    final t=LedgerTokens.of(context);
    final color=t.category(summary.allocation);
    final target=summary.targetMinor;
    final actual=summary.actualMinor;
    final ratio=target>0 ? actual/target : actual>0 ? 1.0 : 0.0;
    final percentage=target>0 ? '${(ratio*100).round()}%' :
      actual>0 ? '∞%' : actual<0 ? '−∞%' : '—';
    final overflow=overflowFractions ?? (ratio>1 ? [ratio-1] : <double>[]);
    return GlassCard(tint:color,lighting:lighting,seed:summary.allocation.index+3,
      padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),
      child:ConstrainedBox(constraints:const BoxConstraints(minHeight:60),
        child:Column(mainAxisSize:MainAxisSize.min,mainAxisAlignment:MainAxisAlignment.spaceBetween,
          children:[
            FinancialMetric(label:summary.allocation.label,
              value:'${money(actual)} / ${money(target)} · $percentage',inline:true),
            const SizedBox(height:6),
            ProgressBar(fraction:ratio,color:color,reducedMotion:reducedMotion),
            const SizedBox(height:12),
            OverflowTrackViewport(emptyColor:color,rows:[
              for(final f in overflow) ProgressBar(fraction:f,
                color:summary.allocation==Allocation.saving ? t.success : t.error,
                reducedMotion:reducedMotion)
            ]),
          ],
        ),
      ),
    );
  }
}

class SegmentedProgressBar extends StatelessWidget {
  const SegmentedProgressBar({super.key,required this.segments});
  final List<AllocationSummary> segments;
  @override
  Widget build(BuildContext context) {
    final t=LedgerTokens.of(context);
    return ClipRRect(borderRadius:BorderRadius.circular(6),child:SizedBox(height:12,
      child:Row(children:[
        for(final s in segments.where((s)=>s.actualMinor>0))
          Expanded(flex:s.actualMinor,child:ColoredBox(color:t.category(s.allocation))),
      ]),
    ));
  }
}
