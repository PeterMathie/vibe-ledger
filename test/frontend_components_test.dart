import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vibe_ledger/main.dart';
import 'package:vibe_ledger/data/fixture_ledger.dart';
import 'package:vibe_ledger/presentation/design_system/progress.dart';
import 'package:vibe_ledger/presentation/design_system/scroll_list.dart';

void main(){
  test('fixture category and allocation sums reconcile',(){
    const fixture=FixtureLedger();
    for(final allocation in fixture.allocations){
      expect(fixture.categories.where((c)=>c.allocation==allocation.allocation)
        .fold<int>(0,(sum,c)=>sum+c.amountMinor),allocation.actualMinor);
    }
  });

  testWidgets('overflow tracks are constrained to one visible 12px row',(tester) async {
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:Center(
      child:SizedBox(width:334,child:OverflowTrackViewport(emptyColor:Colors.grey,
        rows:List.generate(4,(i)=>ColoredBox(key:ValueKey('row-$i'),color:Colors.red))))))));
    final viewport=find.byKey(const ValueKey('overflow-track-viewport'));
    expect(tester.getSize(viewport).height,12);
    final scroll= tester.widget<ListView>(find.descendant(of:viewport,matching:find.byType(ListView)));
    expect(scroll.clipBehavior,Clip.hardEdge);
    await tester.drag(viewport,const Offset(0,-48));
    await tester.pumpAndSettle();
    final position=tester.state<ScrollableState>(find.descendant(of:viewport,matching:find.byType(Scrollable))).position;
    expect(position.pixels,greaterThan(0));
  });

  testWidgets('list fade is removed when the end is reached',(tester) async {
    await tester.pumpWidget(MaterialApp(home:Scaffold(body:SizedBox(height:180,
      child:ScrollList(itemCount:10,stride:60,itemBuilder:(_,i)=>Text('Row $i'))))));
    expect(tester.widget<EdgeFadeMask>(find.byType(EdgeFadeMask)).enabled,isTrue);
    await tester.drag(find.byType(ListView),const Offset(0,-1000));
    await tester.pumpAndSettle();
    expect(tester.widget<EdgeFadeMask>(find.byType(EdgeFadeMask)).enabled,isFalse);
  });

  testWidgets('four-tab fixture shell opens at the reference Pixel viewport',(tester) async {
    tester.view.devicePixelRatio=1;
    tester.view.physicalSize=const Size(412,925);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const LedgerPreviewApp());
    await tester.pumpAndSettle();
    expect(find.text('Monthly budget'),findsOneWidget);
    await tester.tap(find.text('Breakdown').last);
    await tester.pumpAndSettle();
    expect(find.text('Total budget'),findsOneWidget);
    await tester.tap(find.text('Trends').last);
    await tester.pumpAndSettle();
    expect(find.text('Total activity'),findsOneWidget);
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Appearance'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
