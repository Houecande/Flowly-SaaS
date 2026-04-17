import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../core/providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  // Simplified translation helper for immediate functionality
  String t(String key, Locale locale) {
    final isEn = locale.languageCode == 'en';
    final map = isEn ? {
      'settings': 'Settings',
      'notifications': 'Notifications',
      'email_notif': 'Email Notifications',
      'email_sub': 'Get updates via email',
      'push_notif': 'Push Notifications',
      'push_sub': 'Real-time browser alerts',
      'deadline_notif': 'Deadline Reminders',
      'deadline_sub': 'Alerts 24h before a deadline',
      'appearance': 'Appearance',
      'dark_mode': 'Dark Mode',
      'theme_sub': 'Switch between light and dark',
      'language': 'Language',
      'about': 'About',
      'version': 'Version',
      'dev_by': 'Developed by',
      'contact': 'Contact',
      'timezone': 'Timezone',
    } : {
      'settings': 'Paramètres',
      'notifications': 'Notifications',
      'email_notif': 'Notifications par email',
      'email_sub': 'Recevez les mises à jour par email',
      'push_notif': 'Notifications push',
      'push_sub': 'Alertes en temps réel dans le navigateur',
      'deadline_notif': 'Rappels de deadline',
      'deadline_sub': 'Alertes 24h avant une échéance',
      'appearance': 'Apparence',
      'dark_mode': 'Mode sombre',
      'theme_sub': 'Basculez entre le mode clair et sombre',
      'language': 'Langue',
      'about': 'À propos',
      'version': 'Version',
      'dev_by': 'Développé par',
      'contact': 'Contact',
      'timezone': 'Fuseau horaire',
    };
    return map[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeProvider);
    final notifs = ref.watch(notificationSettingsProvider);
    final isDark = themeMode == ThemeMode.dark;

    final bgColor = isDark ? FlowlyTheme.darkBg : FlowlyTheme.lightBg;
    final surfaceColor = isDark ? FlowlyTheme.darkSurface : FlowlyTheme.lightSurface;
    final borderColor = isDark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder;
    final textColor = isDark ? FlowlyTheme.darkText : FlowlyTheme.lightText;
    final subColor = isDark ? FlowlyTheme.darkTextSub : FlowlyTheme.lightTextSub;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(children: [
        _buildTopBar(surfaceColor, borderColor, textColor, subColor, locale),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(children: [
                  _buildSection(
                    t('notifications', locale),
                    Icons.notifications_outlined,
                    _buildNotifications(notifs, textColor, subColor),
                    surfaceColor, borderColor, textColor, subColor
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    t('appearance', locale),
                    Icons.palette_outlined,
                    _buildAppearance(themeMode, textColor, subColor, locale),
                    surfaceColor, borderColor, textColor, subColor
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    t('language', locale),
                    Icons.language,
                    _buildLanguage(locale, textColor),
                    surfaceColor, borderColor, textColor, subColor
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    t('about', locale),
                    Icons.info_outline,
                    _buildAbout(textColor, subColor, locale),
                    surfaceColor, borderColor, textColor, subColor
                  ),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildTopBar(Color surface, Color border, Color text, Color sub, Locale locale) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(color: border, width: 0.5))),
      child: SafeArea(
        bottom: false,
        child: Row(children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios, size: 18, color: text)),
          const SizedBox(width: 8),
          Text(t('settings', locale), style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, color: text)),
        ]),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget content, 
      Color surface, Color border, Color text, Color sub) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10, offset: const Offset(0, 4))
        ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 20, color: FlowlyTheme.blue),
            const SizedBox(width: 12),
            Text(title, style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w600, color: text)),
          ]),
          const SizedBox(height: 20),
          content,
        ]),
    );
  }

  Widget _buildNotifications(Map<String, bool> notifs, Color text, Color sub) {
    return Column(children: [
      _switchRow(
        t('email_notif', ref.read(localeProvider)),
        t('email_sub', ref.read(localeProvider)),
        notifs['email']!,
        (v) => ref.read(notificationSettingsProvider.notifier).update((state) => {...state, 'email': v}),
        text, sub
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Divider(height: 1),
      ),
      _switchRow(
        t('push_notif', ref.read(localeProvider)),
        t('push_sub', ref.read(localeProvider)),
        notifs['push']!,
        (v) => ref.read(notificationSettingsProvider.notifier).update((state) => {...state, 'push': v}),
        text, sub
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Divider(height: 1),
      ),
      _switchRow(
        t('deadline_notif', ref.read(localeProvider)),
        t('deadline_sub', ref.read(localeProvider)),
        notifs['deadline']!,
        (v) => ref.read(notificationSettingsProvider.notifier).update((state) => {...state, 'deadline': v}),
        text, sub
      ),
    ]);
  }

  Widget _switchRow(String title, String subtitle, bool value, 
      Function(bool) onChanged, Color text, Color sub) {
    return Row(children: [
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500, color: text)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 12, color: sub)),
        ])),
      Switch(
        value: value,
        onChanged: onChanged,
        activeColor: FlowlyTheme.blue),
    ]);
  }

  Widget _buildAppearance(ThemeMode mode, Color text, Color sub, Locale locale) {
    final isDark = mode == ThemeMode.dark;
    return Row(children: [
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('dark_mode', locale), style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500, color: text)),
          const SizedBox(height: 4),
          Text(t('theme_sub', locale), style: TextStyle(
            fontSize: 12, color: sub)),
        ])),
      Switch(
        value: isDark,
        onChanged: (v) {
          ref.read(themeProvider.notifier).state = v ? ThemeMode.dark : ThemeMode.light;
        },
        activeColor: FlowlyTheme.blue),
    ]);
  }

  Widget _buildLanguage(Locale currentLocale, Color text) {
    return Row(
      children: [
        _langChip('Français', '🇫🇷', const Locale('fr'), currentLocale),
        const SizedBox(width: 12),
        _langChip('English', '🇬🇧', const Locale('en'), currentLocale),
      ],
    );
  }

  Widget _langChip(String label, String flag, Locale locale, Locale current) {
    final isSelected = current == locale;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(localeProvider.notifier).state = locale,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? FlowlyTheme.blue.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? FlowlyTheme.blue : (ref.read(themeProvider) == ThemeMode.dark ? FlowlyTheme.darkBorder : FlowlyTheme.lightBorder),
              width: isSelected ? 1.5 : 1)),
          child: Column(children: [
            Text(flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(
              fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? FlowlyTheme.blue : (ref.read(themeProvider) == ThemeMode.dark ? FlowlyTheme.darkText : FlowlyTheme.lightText))),
          ]),
        ),
      ),
    );
  }

  Widget _buildAbout(Color text, Color sub, Locale locale) {
    return Column(children: [
      _aboutRow(t('version', locale), '1.0.0', text, sub),
      const SizedBox(height: 12),
      _aboutRow(t('dev_by', locale), 'BLADE CORP', text, sub),
      const SizedBox(height: 12),
      _aboutRow(t('contact', locale), 'contact@flowly.io', text, sub),
      const SizedBox(height: 12),
      _aboutRow(t('timezone', locale), DateTime.now().timeZoneName, text, sub),
    ]);
  }

  Widget _aboutRow(String label, String value, Color text, Color sub) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: sub)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: text)),
      ]);
  }
}