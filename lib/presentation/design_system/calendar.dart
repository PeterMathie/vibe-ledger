import 'package:flutter/material.dart';
import 'glass.dart';
import 'tokens.dart';
import 'controls.dart';

class CalendarCell extends StatelessWidget {
  const CalendarCell({super.key,required this.date,required this.spendMinor,
    required this.allowanceMinor,this.onTap});
  final DateTime date;
  final int spendMinor,allowanceMinor;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context){
    final t=LedgerTokens.of(context);
    final ratio=allowanceMinor>0?(spendMinor/allowanceMinor).clamp(0.0,1.0).toDouble():0.0;
    final colors=t.heatmap;
    final tint=ratio<.5?Color.lerp(colors[0],colors[1],ratio/.5)!:
      ratio<.8?Color.lerp(colors[1],colors[2],(ratio-.5)/.3)!:
        Color.lerp(colors[2],colors[3],(ratio-.8)/.2)!;
    return Semantics(button:onTap!=null,label:'${date.day}/${date.month}, ${money(spendMinor)}',
      child:InkWell(onTap:onTap,child:GlassSurface(radius:4,child:
        GlassLighting(radius:4,tint:tint,child:EdgeHighlights(radius:4,tint:tint,
          child:Container(height:46,color:tint.withOpacity(.14),
            child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
              Text('${date.day}',style:TextStyle(color:t.primary,fontSize:12)),
              Text(money(spendMinor),style:TextStyle(color:t.secondary,fontSize:12)),
            ])),
        )),
      )));
  }
}

class CalendarGrid extends StatelessWidget {
  const CalendarGrid({super.key,required this.weekStart,required this.spends,
    required this.onPrevious,required this.onNext,required this.onDay});
  final DateTime weekStart;
  final List<int> spends;
  final VoidCallback? onPrevious,onNext;
  final ValueChanged<int> onDay;
  @override
  Widget build(BuildContext context){
    const months=['January','February','March','April','May','June','July','August','September','October','November','December'];
    final end=DateTime(weekStart.year,weekStart.month,weekStart.day+6);
    final startLabel=weekStart.month==end.month?'${weekStart.day}':'${weekStart.day} ${months[weekStart.month-1]}';
    return Column(mainAxisSize:MainAxisSize.min,children:[
      PeriodSelector(label:'$startLabel – ${end.day} ${months[end.month-1]}',onPrevious:onPrevious,onNext:onNext),
      Row(children:[for(final d in ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'])
        Expanded(child:Center(child:Text(d,style:Theme.of(context).textTheme.bodySmall)))]),
      const SizedBox(height:4),
      Row(children:[for(int i=0;i<7;i++) ...[
        if(i>0)const SizedBox(width:6),
        Expanded(child:CalendarCell(date:DateTime(weekStart.year,weekStart.month,weekStart.day+i),
          spendMinor:spends[i],allowanceMinor:7000,onTap:()=>onDay(i))),
      ]]),
    ]);
  }
}

class SpendingGradientLegend extends StatelessWidget {
  const SpendingGradientLegend({super.key});
  @override
  Widget build(BuildContext context){
    final t=LedgerTokens.of(context);
    return Row(children:[
      const Text('£0',style:TextStyle(fontSize:10)),const SizedBox(width:16),
      Expanded(child:Container(height:6,decoration:BoxDecoration(
        borderRadius:BorderRadius.circular(3),gradient:LinearGradient(
          colors:t.heatmap.map((c)=>c.withOpacity(.22)).toList(),stops:const [0,.5,.8,1])))),
      const SizedBox(width:16),const Text('£70+',style:TextStyle(fontSize:10)),
    ]);
  }
}
