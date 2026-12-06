import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import '../../domain/allocation.dart';
import 'glass.dart';
import 'progress.dart';
import 'tokens.dart';

/// Fixture-only chart renderer. A signed, calendar-aware bucket view model must
/// replace these synthetic positive-only buckets before application integration.
class ActivityChart extends StatelessWidget {
  const ActivityChart({super.key,required this.totals,required this.lighting});
  final List<AllocationSummary> totals;
  final LightingMode lighting;
  @override
  Widget build(BuildContext context){
    final t=LedgerTokens.of(context);
    final total=totals.fold<int>(0,(v,s)=>v+s.actualMinor);
    return GlassCard(lighting:lighting,padding:const EdgeInsets.all(16),child:Column(children:[
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Expanded(child:FinancialMetric(label:'Total activity',value:money(total))),
        Text('2 days intervals',style:TextStyle(color:t.secondary,fontSize:12)),
      ]),
      const SizedBox(height:14),
      Expanded(child:CustomPaint(size:Size.infinite,painter:_PreviewChartPainter(
        amounts:totals.map((s)=>s.actualMinor).toList(),
        colors:totals.map((s)=>t.category(s.allocation)).toList(),text:t.secondary))),
      const SizedBox(height:8),
      Text('Pinch to zoom',style:TextStyle(color:t.secondary,fontSize:11)),
    ]));
  }
}
class _PreviewChartPainter extends CustomPainter {
  const _PreviewChartPainter({required this.amounts,required this.colors,required this.text});
  final List<int> amounts;
  final List<Color> colors;
  final Color text;
  void label(Canvas c,String value,Offset offset){
    final p=TextPainter(text:TextSpan(text:value,style:TextStyle(color:text,fontSize:10)),
      textDirection:TextDirection.ltr)..layout();
    p.paint(c,offset);
  }
  @override
  void paint(Canvas c,Size s){
    const weights=[35,2,3,4,2,1,6,2,3,5,2,5,4,3,3];
    final weightTotal=weights.reduce((a,b)=>a+b);
    final total=amounts.fold<int>(0,(a,b)=>a+b);
    final top=math.max(200.0,(total/100*35/weightTotal/200).ceil()*200.0);
    final plot=Rect.fromLTRB(40,8,s.width-2,math.max(10.0,s.height-22));
    if(plot.width<=0||plot.height<=0)return;
    for(int i=0;i<=6;i++){
      final y=plot.bottom-i*plot.height/6;
      c.drawLine(Offset(plot.left,y),Offset(plot.right,y),Paint()..color=text.withOpacity(.16)..strokeWidth=.6);
      label(c,'£${(i*top/6).round()}',Offset(0,y-5));
    }
    final step=plot.width/weights.length;
    for(int i=0;i<weights.length;i++){
      var y=plot.bottom;
      for(int j=0;j<amounts.length;j++){
        final h=math.max(0.0,(amounts[j]/100*weights[i]/weightTotal)/top*plot.height);
        if(h<=0)continue;
        final r=Rect.fromLTWH(plot.left+i*step+step*.1,y-h,step*.8,h);
        c.drawRect(r,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
          colors:[colors[j].withOpacity(.62),colors[j].withOpacity(.30)]).createShader(r));
        c.drawRect(r,Paint()..color=colors[j].withOpacity(.9)..style=PaintingStyle.stroke..strokeWidth=1);
        y-=h;
      }
    }
    for(int i=1;i<weights.length;i+=3)label(c,'${2*i+1} Nov',Offset(plot.left+i*step-5,plot.bottom+8));
  }
  @override
  bool shouldRepaint(covariant _PreviewChartPainter old)=>true;
}
