import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import '../../domain/allocation.dart';
import '../design_system/allocation_ring.dart';
import '../design_system/calendar.dart';
import '../design_system/progress.dart';
import '../design_system/tokens.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key,required this.state});
  final PreviewState state;
  @override
  Widget build(BuildContext context) {
    final t=LedgerTokens.of(context);
    final allocations=state.repository.allocations;
    return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:380),
      child:Column(children:[
        Expanded(child:LayoutBuilder(builder:(context,box){
          final diameter=MediaQuery.sizeOf(context).width<400?192.0:208.0;
          final ringHeight=diameter+92;
          return SingleChildScrollView(clipBehavior:Clip.hardEdge,child:Column(
            crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Padding(padding:const EdgeInsets.fromLTRB(11,18,11,0),child:Column(
                crossAxisAlignment:CrossAxisAlignment.start,children:[
                  Text('Hi Peter,',style:TextStyle(fontSize:16,color:t.primary,fontWeight:FontWeight.w500)),
                  const SizedBox(height:3),
                  Text.rich(TextSpan(style:TextStyle(fontSize:13,color:t.primary),children:[
                    TextSpan(text:"You're on track",style:TextStyle(color:t.success)),
                    const TextSpan(text:'  — feel free to have more fun.'),
                  ])),
                ],
              )),
              SizedBox(height:ringHeight,child:AllocationEditorPreview(allocations:allocations,diameter:diameter)),
              const SizedBox(height:15.5),
              Padding(padding:const EdgeInsets.symmetric(horizontal:11),child:Column(children:[
                for(final s in allocations)...[
                  BudgetProgressCard(summary:s,lighting:state.lighting,reducedMotion:state.reducedMotion),
                  if(s!=allocations.last)const SizedBox(height:8),
                ],
                SizedBox(height:math.max(16.0,box.maxHeight-18-38-ringHeight-15.5-256-100).toDouble()),
                CalendarGrid(weekStart:DateTime(2026,11,9),spends:state.repository.weekSpendingMinor,
                  onPrevious:null,onNext:null,onDay:(i)=>showModalBottomSheet<void>(
                    context:context,builder:(context)=>SafeArea(child:Padding(
                      padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
                        Text('${9+i} November',style:Theme.of(context).textTheme.titleLarge),
                        FinancialMetric(label:'Total spending',value:money(state.repository.weekSpendingMinor[i])),
                        const SizedBox(height:16),
                        const Text('Synthetic preview · transaction detail not wired'),
                      ]))))),
              ])),
            ],
          ));
        })),
        const Padding(padding:EdgeInsets.fromLTRB(11,8,11,16),child:SpendingGradientLegend()),
      ]),
    ));
  }
}

/// The ring itself is dynamic. The lock and leader graphics require the original
/// static assets/geometry validation; editing is intentionally not active yet.
class AllocationEditorPreview extends StatelessWidget {
  const AllocationEditorPreview({super.key,required this.allocations,required this.diameter});
  final List<AllocationSummary> allocations;
  final double diameter;
  @override
  Widget build(BuildContext context) {
    final total=allocations.fold<int>(0,(v,s)=>v+s.targetMinor);
    return Stack(alignment:Alignment.center,children:[
      AllocationRing(allocations:allocations,diameter:diameter),
      Positioned(left:0,top:56,child:_label(context,allocations[2],total,TextAlign.left)),
      Positioned(left:0,bottom:28,child:_label(context,allocations[1],total,TextAlign.left)),
      Positioned(right:0,top:diameter/2+32,child:_label(context,allocations[0],total,TextAlign.right)),
    ]);
  }
  Widget _label(BuildContext context,AllocationSummary s,int total,TextAlign align){
    final t=LedgerTokens.of(context);
    return Column(crossAxisAlignment:align==TextAlign.left?CrossAxisAlignment.start:CrossAxisAlignment.end,children:[
      Text(s.allocation.label,style:TextStyle(fontSize:12,color:t.primary)),
      Container(height:1,width:66,color:t.category(s.allocation)),
      Text('${total==0?0:(100*s.targetMinor/total).round()}% · ${money(s.targetMinor)}',
        style:TextStyle(color:t.secondary,fontSize:12)),
    ]);
  }
}
