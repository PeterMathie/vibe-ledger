import 'package:flutter/material.dart';
import 'tokens.dart';

class ControlSurface extends StatelessWidget {
  const ControlSurface({super.key,required this.child,this.radius=8,this.selected=false});
  final Widget child;
  final double radius;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final t=LedgerTokens.of(context);
    return DecoratedBox(decoration:BoxDecoration(
      color:selected? t.selected.withOpacity(.12):t.surface,
      borderRadius:BorderRadius.circular(radius),
      border:Border.all(color:selected?t.selected:t.border,width:selected?2:1)),
      child:child);
  }
}

class SelectionPill extends StatelessWidget {
  const SelectionPill({super.key,required this.label,required this.selected,required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(selected:selected,button:true,
    child:InkWell(borderRadius:BorderRadius.circular(24),onTap:onTap,
      child:Center(child:Container(
        padding:const EdgeInsets.symmetric(horizontal:8),
        alignment:Alignment.center,
        decoration:selected?BoxDecoration(
          color:LedgerTokens.of(context).selected.withOpacity(.12),
          borderRadius:BorderRadius.circular(22),
          border:Border.all(color:LedgerTokens.of(context).selected,width:2)):null,
        child:Text(label,textAlign:TextAlign.center,style:TextStyle(
          fontSize:13,color:selected?LedgerTokens.of(context).primary:LedgerTokens.of(context).secondary)),
      )),
    ),
  );
}

class LedgerSegmentedControl extends StatelessWidget {
  const LedgerSegmentedControl({super.key,required this.options,required this.selected,
    required this.onChanged});
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context)=>ControlSurface(radius:24,child:ConstrainedBox(
    constraints:const BoxConstraints(minHeight:44),
    child:Padding(padding:const EdgeInsets.all(4),child:Row(children:[
      for(int i=0;i<options.length;i++) Expanded(child:SizedBox(height:36,
        child:SelectionPill(label:options[i],selected:i==selected,onTap:()=>onChanged(i))))
    ])),
  ));
}

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({super.key,required this.label,required this.onPrevious,
    required this.onNext});
  final String label;
  final VoidCallback? onPrevious,onNext;
  @override
  Widget build(BuildContext context)=>Row(children:[
    SizedBox(width:44,height:44,child:TextButton(
      onPressed:onPrevious,style:TextButton.styleFrom(padding:EdgeInsets.zero),
      child:Text('‹',style:TextStyle(fontSize:23,color:LedgerTokens.of(context).primary)))),
    Expanded(child:Text(label,textAlign:TextAlign.center)),
    SizedBox(width:44,height:44,child:TextButton(
      onPressed:onNext,style:TextButton.styleFrom(padding:EdgeInsets.zero),
      child:Text('›',style:TextStyle(fontSize:23,color:LedgerTokens.of(context).primary)))),
  ]);
}
