import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/allocation.dart';
import 'tokens.dart';

/// Figma AllocationRing: financial arcs use angular (not radial) alpha stops.
/// Values are supplied by the preview; no allocation editing/persistence yet.
class AllocationRing extends StatelessWidget {
  const AllocationRing({super.key,required this.allocations,this.diameter=208});
  final List<AllocationSummary> allocations;
  final double diameter;
  @override
  Widget build(BuildContext context) {
    final t=LedgerTokens.of(context);
    final total=allocations.fold<int>(0,(v,s)=>v+s.targetMinor);
    return SizedBox.square(dimension:diameter,child:Stack(alignment:Alignment.center,
      children:[
        Positioned.fill(child:CustomPaint(painter:_RingPainter(
          values:allocations.map((s)=>s.targetMinor).toList(),
          colors:allocations.map((s)=>t.category(s.allocation)).toList(),dark:t.dark))),
        Column(mainAxisSize:MainAxisSize.min,children:[
          Text(money(total),style:TextStyle(color:t.primary,fontSize:26,fontWeight:FontWeight.w600)),
          Text('Monthly budget',style:TextStyle(color:t.secondary,fontSize:12)),
        ]),
      ],
    ));
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.values,required this.colors,required this.dark});
  final List<int> values;
  final List<Color> colors;
  final bool dark;
  @override
  void paint(Canvas canvas,Size size){
    final total=values.fold<int>(0,(v,e)=>v+math.max(e,0));
    if(total==0)return;
    const thickness=32.0;
    final radius=(size.shortestSide-thickness)/2;
    final rect=Rect.fromCircle(center:size.center(Offset.zero),radius:radius);
    final gap=5/radius;
    final alphas=dark?const [.95,.75,.46,.20,.10,.20,.46,.75,.95]:
      const [.95,.81,.59,.42,.34,.42,.59,.81,.95];
    const stops=[0.0,.125,.25,.375,.5,.625,.75,.875,1.0];
    var start=0.0;
    // Rotated coordinate system so SweepGradient starts at 12 o'clock.
    canvas.save();
    final center=size.center(Offset.zero);
    canvas.translate(center.dx,center.dy);
    canvas.rotate(-math.pi/2);
    canvas.translate(-center.dx,-center.dy);
    for(int i=0;i<values.length;i++){
      final angle=2*math.pi*math.max(values[i],0)/total;
      if(angle<=gap){start+=angle;continue;}
      final a=start+gap/2;
      final sweep=angle-gap;
      final c=colors[i];
      final base=Paint()..style=PaintingStyle.stroke..strokeWidth=thickness
        ..color=c.withOpacity(.24);
      canvas.drawArc(rect,a,sweep,false,base);
      final shader=SweepGradient(startAngle:a,endAngle:a+sweep,stops:stops,
        colors:alphas.map((alpha)=>c.withOpacity(alpha)).toList()).createShader(rect);
      canvas.drawArc(rect,a,sweep,false,Paint()..style=PaintingStyle.stroke
        ..strokeWidth=thickness..shader=shader);
      start+=angle;
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _RingPainter old)=>true;
}
