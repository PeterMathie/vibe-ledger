import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import '../../domain/allocation.dart';
import '../design_system/controls.dart';
import '../design_system/glass.dart';
import '../design_system/progress.dart';
import '../design_system/scroll_list.dart';
import '../design_system/tokens.dart';

class BreakdownPage extends StatefulWidget {
  const BreakdownPage({super.key,required this.state});
  final PreviewState state;
  @override
  State<BreakdownPage> createState()=>_BreakdownPageState();
}
class _BreakdownPageState extends State<BreakdownPage> {
  int scope=0;
  @override
  Widget build(BuildContext context){
    final all=widget.state.repository.allocations;
    final selected=scope==0?all:all.where((s)=>s.allocation.index==scope-1).toList();
    final categories=widget.state.repository.categories.where((c)=>scope==0||c.allocation.index==scope-1).toList();
    final target=selected.fold<int>(0,(v,s)=>v+s.targetMinor);
    final actual=selected.fold<int>(0,(v,s)=>v+s.actualMinor);
    final t=LedgerTokens.of(context);
    return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:358),child:Column(children:[
      const SizedBox(height:18),
      const PeriodSelector(label:'November 2026',onPrevious:null,onNext:null),
      const SizedBox(height:16),
      LedgerSegmentedControl(options:const ['Overview','Living','Fun','Saving'],selected:scope,
        onChanged:(i)=>setState(()=>scope=i)),
      const SizedBox(height:16),
      if(scope==0) GlassCard(lighting:widget.state.lighting,child:Column(children:[
        FinancialMetric(label:'Total budget',value:'${money(actual)} / ${money(target)} · ${(100*actual/target).toStringAsFixed(1)}%',inline:true),
        const SizedBox(height:12),SegmentedProgressBar(segments:selected),
        const SizedBox(height:12),ProgressBar(fraction:(actual-target)/target,color:t.error),
      ])) else BudgetProgressCard(summary:selected.single,lighting:widget.state.lighting),
      const SizedBox(height:16),
      const ControlSurface(radius:24,child:SizedBox(height:44,child:Center(child:Text('Categories')))),
      const SizedBox(height:14),
      Expanded(child:CategoryList(key:ValueKey(scope),categories:categories,totalMinor:actual)),
    ])));
  }
}
