import 'package:flutter/material.dart';
import '../data/fixture_ledger.dart';

enum LightingMode { randomised, fixed, environmental, matte }

class PreviewState extends ChangeNotifier {
  PreviewState(this.repository);
  final LedgerPreviewRepository repository;
  ThemeMode theme = ThemeMode.dark;
  LightingMode lighting = LightingMode.randomised;
  bool reducedMotion = false;
  bool haptics = true;

  void setTheme(ThemeMode value) { theme = value; notifyListeners(); }
  void setLighting(LightingMode value) { lighting = value; notifyListeners(); }
  void setReducedMotion(bool value) { reducedMotion = value; notifyListeners(); }
  void setHaptics(bool value) { haptics = value; notifyListeners(); }
}
