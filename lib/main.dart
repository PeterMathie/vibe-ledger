import 'package:flutter/material.dart';
import 'application/preview_state.dart';
import 'data/fixture_ledger.dart';
import 'presentation/design_system/tokens.dart';
import 'presentation/screens/home_page.dart';
import 'presentation/screens/breakdown_page.dart';
import 'presentation/screens/trends_page.dart';
import 'presentation/screens/settings_page.dart';

void main()=>runApp(const LedgerPreviewApp());

/// Development-only fixture shell. Do not add real data or distribute as a
/// production app until native authentication and encryption gates are met.
class LedgerPreviewApp extends StatefulWidget {
  const LedgerPreviewApp({super.key});
  @override
  State<LedgerPreviewApp> createState()=>_LedgerPreviewAppState();
}
class _LedgerPreviewAppState extends State<LedgerPreviewApp>{
  final state=PreviewState(const FixtureLedger());
  @override
  void dispose(){state.dispose();super.dispose();}
  @override
  Widget build(BuildContext context)=>ListenableBuilder(listenable:state,builder:(context,_)=>
    MaterialApp(title:'Vibe Ledger · Fixture preview',debugShowCheckedModeBanner:false,
      theme:const LedgerTokens(false).theme(),darkTheme:const LedgerTokens(true).theme(),
      themeMode:state.theme,home:LedgerShell(state:state)));
}

class LedgerShell extends StatefulWidget {
  const LedgerShell({super.key,required this.state});
  final PreviewState state;
  @override
  State<LedgerShell> createState()=>_LedgerShellState();
}
class _LedgerShellState extends State<LedgerShell>{
  int page=0;
  @override
  Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(bottom:false,child:Padding(padding:const EdgeInsets.symmetric(horizontal:16),
      child:IndexedStack(index:page,children:[
        HomePage(state:widget.state),BreakdownPage(state:widget.state),
        TrendsPage(state:widget.state),SettingsPage(state:widget.state),
      ]))),
    bottomNavigationBar:LedgerNavigationBar(selected:page,onChanged:(i)=>setState(()=>page=i)),
  );
}

/// Figma 34:104. Icon slots intentionally empty until original SVG export succeeds.
class LedgerNavigationBar extends StatelessWidget {
  const LedgerNavigationBar({super.key,required this.selected,required this.onChanged});
  final int selected;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context){
    final t=LedgerTokens.of(context);
    const labels=['Home','Breakdown','Trends','Settings'];
    return ColoredBox(color:t.surface,child:SafeArea(top:false,child:SizedBox(height:66,
      child:Row(children:[
        for(int i=0;i<labels.length;i++)
          Expanded(child:Semantics(button:true,selected:selected==i,child:InkWell(
            onTap:()=>onChanged(i),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
              const SizedBox(height:24,width:24),const SizedBox(height:4),
              Text(labels[i],style:TextStyle(fontSize:12,color:selected==i?t.primary:t.secondary,
                fontWeight:selected==i?FontWeight.w500:FontWeight.w400)),
            ]),
          ))),
      ]),
    )));
  }
}
