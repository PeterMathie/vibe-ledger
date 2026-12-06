import 'package:flutter/material.dart';
import '../../domain/allocation.dart';
import 'tokens.dart';

/// True alpha mask, not a black overlay. Only applied while content remains below.
class EdgeFadeMask extends StatelessWidget {
  const EdgeFadeMask({super.key,required this.child,required this.enabled,this.distance=24});
  final Widget child;
  final bool enabled;
  final double distance;
  @override
  Widget build(BuildContext context) {
    if(!enabled) return child;
    return ShaderMask(blendMode:BlendMode.dstIn,
      shaderCallback:(rect)=>LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
        colors:const [Colors.white,Colors.white,Colors.transparent],
        stops:[0,(1-distance/rect.height).clamp(0.0,1.0).toDouble(),1],
      ).createShader(rect),child:child);
  }
}

class ScrollList extends StatefulWidget {
  const ScrollList({super.key,required this.itemCount,required this.itemBuilder,
    this.stride=60});
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double stride;
  @override
  State<ScrollList> createState()=>_ScrollListState();
}
class _ScrollListState extends State<ScrollList> {
  final controller=ScrollController();
  @override
  void dispose(){controller.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>LayoutBuilder(builder:(context,constraints){
    final stride=widget.stride*MediaQuery.textScalerOf(context).scale(1).clamp(1.0,3.0);
    return AnimatedBuilder(animation:controller,builder:(context,_){
      final offset=controller.hasClients?controller.offset:0.0;
      final remaining=widget.itemCount*stride-constraints.maxHeight-offset;
      return EdgeFadeMask(enabled:remaining>.5,child:ListView.builder(
        controller:controller,primary:false,padding:EdgeInsets.zero,clipBehavior:Clip.hardEdge,
        itemExtent:stride.toDouble(),itemCount:widget.itemCount,itemBuilder:widget.itemBuilder,
      ));
    });
  });
}

class CategorySwatch extends StatelessWidget {
  const CategorySwatch({super.key,required this.color,this.secondary});
  final Color color;
  final Color? secondary;
  @override
  Widget build(BuildContext context)=>SizedBox(width:40,height:40,
    child:DecoratedBox(decoration:BoxDecoration(borderRadius:BorderRadius.circular(8),
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[color,secondary??color]))));
}

class LedgerListRow extends StatelessWidget {
  const LedgerListRow({super.key,required this.title,required this.subtitle,
    required this.amount,required this.detail,required this.color,this.onTap});
  final String title,subtitle,amount,detail;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context){
    final t=LedgerTokens.of(context);
    return InkWell(onTap:onTap,child:Row(children:[
      CategorySwatch(color:color),const SizedBox(width:12),
      Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,
        crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(fontSize:14,color:t.primary)),
          const SizedBox(height:3),Text(subtitle,style:TextStyle(fontSize:12,color:t.secondary))])),
      Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.end,
        children:[Text(amount,style:TextStyle(fontSize:14,color:t.primary)),
          const SizedBox(height:3),Text(detail,style:TextStyle(fontSize:12,color:t.secondary))]),
      if(onTap!=null) Padding(padding:const EdgeInsets.only(left:10,right:5),
        child:Text('›',style:TextStyle(fontSize:19,color:t.secondary))),
    ]));
  }
}

class CategoryList extends StatelessWidget {
  const CategoryList({super.key,required this.categories,required this.totalMinor,
    this.onTap,this.stride=60});
  final List<CategorySummary> categories;
  final int totalMinor;
  final ValueChanged<CategorySummary>? onTap;
  final double stride;
  @override
  Widget build(BuildContext context)=>ScrollList(stride:stride,itemCount:categories.length,
    itemBuilder:(context,i){
      final category=categories[i];
      return LedgerListRow(title:category.name,subtitle:category.allocation.label,
        amount:money(category.amountMinor,cents:true),
        detail:totalMinor==0?'—':'${(category.amountMinor*100/totalMinor).toStringAsFixed(1)}%',
        color:LedgerTokens.of(context).category(category.allocation),
        onTap:onTap==null?null:()=>onTap!(category));
    });
}
