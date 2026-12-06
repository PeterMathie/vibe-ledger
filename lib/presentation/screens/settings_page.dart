import 'package:flutter/material.dart';
import '../../application/preview_state.dart';
import '../design_system/controls.dart';
import '../design_system/tokens.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key,required this.state});
  final PreviewState state;
  @override
  State<SettingsPage> createState()=>_SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage>{
  String? section;
  static const sections=['Account & syncing','Appearance','Categories','Budget preferences',
    'Accessibility & feedback','Privacy & data'];
  @override
  Widget build(BuildContext context){
    final t=LedgerTokens.of(context);
    return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:358),
      child:ListView(padding:const EdgeInsets.only(top:28),children:[
        Row(children:[
          if(section!=null)TextButton(onPressed:()=>setState(()=>section=null),child:const Text('‹ Back')),
          Expanded(child:Text(section??'Settings',style:Theme.of(context).textTheme.titleLarge)),
        ]),
        const SizedBox(height:24),
        if(section==null)
          for(final name in sections)...[
            ControlSurface(child:InkWell(onTap:()=>setState(()=>section=name),
              child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:12),child:Row(children:[
                Expanded(child:Text(name,style:TextStyle(fontSize:15,color:t.primary))),
                Text('›',style:TextStyle(color:t.secondary,fontSize:20)),
              ])))),
            const SizedBox(height:24),
          ]
        else if(section=='Appearance')...[
          const Text('Theme'),const SizedBox(height:8),
          LedgerSegmentedControl(options:const ['Midnight','Daylight','System'],
            selected:const [ThemeMode.dark,ThemeMode.light,ThemeMode.system].indexOf(widget.state.theme),
            onChanged:(i)=>widget.state.setTheme(const [ThemeMode.dark,ThemeMode.light,ThemeMode.system][i])),
          const SizedBox(height:24),const Text('Lighting'),
          for(final mode in LightingMode.values)
            RadioListTile<LightingMode>(title:Text(switch(mode){
              LightingMode.environmental=>'Follow the day',LightingMode.randomised=>'Randomised',
              LightingMode.fixed=>'Fixed',LightingMode.matte=>'Matte'}),
              value:mode,groupValue:widget.state.lighting,
              onChanged:mode==LightingMode.environmental?null:(v){if(v!=null)widget.state.setLighting(v);}),
        ] else if(section=='Accessibility & feedback')...[
          SwitchListTile(title:const Text('Reduced motion'),value:widget.state.reducedMotion,
            onChanged:widget.state.setReducedMotion),
          SwitchListTile(title:const Text('Haptic feedback'),value:widget.state.haptics,
            onChanged:widget.state.setHaptics),
        ] else if(section=='Account & syncing')
          const Text('Synthetic data preview. Banking integration is disabled.')
        else
          const Text('Design handoff pending. No real financial data is stored in this preview.'),
      ]),
    ));
  }
}
