// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings => 'Settings';

  @override
  String get notifications => 'Notifications';

  @override
  String get emailNotifications => 'Email Notifications';

  @override
  String get emailNotifSub => 'Get updates via email';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get pushNotifSub => 'Real-time browser alerts';

  @override
  String get deadlineReminders => 'Deadline Reminders';

  @override
  String get deadlineNotifSub => 'Alerts 24h before a deadline';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get activeTheme => 'Default active theme';

  @override
  String get language => 'Language';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get developedBy => 'Developed by';

  @override
  String get contact => 'Contact';

  @override
  String get timezone => 'Timezone detected';
}
