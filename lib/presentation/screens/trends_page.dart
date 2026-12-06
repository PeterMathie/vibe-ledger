import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import '../../domain/allocation.dart';
import '../design_system/activity_chart.dart';
import '../design_system/controls.dart';
import '../design_system/scroll_list.dart';

class TrendsPage extends StatefulWidget {
  const TrendsPage({super.key,required this.state});
  final PreviewState state;
  @override
  State<TrendsPage> createState()=>_TrendsPageState();
}
class _TrendsPageState extends State<TrendsPage>{
  int scope=0;
  @override
  Widget build(BuildContext context){
    final all=widget.state.repository.allocations;
    final selected=scope==0?all:all.where((a)=>a.allocation.index==scope-1).toList();
    final rows=scope==0?[
      for(final a in selected) CategorySummary(a.allocation.label,a.allocation,a.actualMinor),
    ]:widget.state.repository.categories.where((a)=>a.allocation.index==scope-1).toList();
    final total=selected.fold<int>(0,(v,s)=>v+s.actualMinor);
    return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:358),child:Column(children:[
      const SizedBox(height:18),
      LedgerSegmentedControl(options:const ['Overview','Living','Fun','Saving'],selected:scope,
        onChanged:(i)=>setState(()=>scope=i)),
      const SizedBox(height:8),
      const PeriodSelector(label:'1 – 30 November 2026',onPrevious:null,onNext:null),
      const SizedBox(height:16),
      Expanded(child:ActivityChart(totals:selected,lighting:widget.state.lighting)),
      const SizedBox(height:8),
      Align(alignment:Alignment.centerLeft,child:Text(scope==0?'Supercategories':'Categories',
        style:Theme.of(context).textTheme.bodySmall)),
      SizedBox(height:244,child:CategoryList(categories:rows,totalMinor:total,stride:60,
        onTap:scope==0?(row)=>setState(()=>scope=row.allocation.index+1):null)),
      const SizedBox(height:16),
    ])));
  }
}
