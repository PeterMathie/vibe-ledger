import 'package:flutter/material.dart';
import '../../domain/allocation.dart';

// Figma palette 5:16; exact reference geometry from DESIGN_HANDOFF.md.
class LedgerTokens {
  const LedgerTokens(this.dark);
  final bool dark;
  static LedgerTokens of(BuildContext context) =>
      LedgerTokens(Theme.of(context).brightness == Brightness.dark);

  Color get canvas => dark ? const Color(0xff0d1219) : const Color(0xffe7ebe8);
  Color get surface => dark ? const Color(0xff171d26) : Colors.white;
  Color get primary => dark ? const Color(0xfff3f5f8) : const Color(0xff252b31);
  Color get secondary => dark ? const Color(0xffbac5d2) : const Color(0xff414c54);
  Color get border => dark ? const Color(0xff7d899b) : const Color(0xff68756f);
  Color get selected => dark ? const Color(0xffa8b5c5) : const Color(0xff46544f);
  Color get success => dark ? const Color(0xff57d9ad) : const Color(0xff14583d);
  Color get error => dark ? const Color(0xfff18a91) : const Color(0xff932b3e);
  Color category(Allocation a) => switch (a) {
    Allocation.living => dark ? const Color(0xffb7c4d1) : const Color(0xff526474),
    Allocation.fun => dark ? const Color(0xff0891b2) : const Color(0xff087e9b),
    Allocation.saving => dark ? const Color(0xff8371c9) : const Color(0xff6554ad),
  };
  List<Color> get heatmap => dark
      ? const [Color(0xff57d9ad),Color(0xffe6cc6c),Color(0xffe6a06c),Color(0xfff18a91)]
      : const [Color(0xff23815f),Color(0xffa98b1d),Color(0xffb66a32),Color(0xffba4351)];
  static const contentWidth = 358.0;
  static const cardRadius = 8.0;
  static const progressHeight = 12.0;
  static const rowGap = 8.0;
  static const navHeight = 66.0;
  static const motionProgress = Duration(milliseconds: 180);
  static const motionScope = Duration(milliseconds: 220);
  static const motionPage = Duration(milliseconds: 320);
  static Duration motion(BuildContext context, Duration full) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : full;

  ThemeData theme() => ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: surface,
    ),
    textTheme: TextTheme(
      bodyMedium: TextStyle(fontSize:14,color:primary),
      bodySmall: TextStyle(fontSize:12,color:secondary),
      titleLarge: TextStyle(fontSize:24,fontWeight:FontWeight.w600,color:primary),
    ),
  );
}

String money(int minor, {bool cents = false}) {
  final digits = (minor.abs() ~/ 100).toString();
  final grouped = digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  final fraction = cents ? '.${(minor.abs() % 100).toString().padLeft(2, '0')}' : '';
  return '${minor < 0 ? '−' : ''}£$grouped$fraction';
}
