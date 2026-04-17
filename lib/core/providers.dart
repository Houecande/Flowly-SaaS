import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = StateProvider<Locale>((ref) {
  return const Locale('fr');
});

final themeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.dark;
});

final notificationSettingsProvider = StateProvider<Map<String, bool>>((ref) {
  return {
    'email': true,
    'push': false,
    'deadline': true,
  };
});