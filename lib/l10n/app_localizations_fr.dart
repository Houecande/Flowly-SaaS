// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get settings => 'Paramètres';

  @override
  String get notifications => 'Notifications';

  @override
  String get emailNotifications => 'Notifications par email';

  @override
  String get emailNotifSub => 'Recevez les mises à jour par email';

  @override
  String get pushNotifications => 'Notifications push';

  @override
  String get pushNotifSub => 'Alertes en temps réel dans le navigateur';

  @override
  String get deadlineReminders => 'Rappels de deadline';

  @override
  String get deadlineNotifSub => 'Alertes 24h avant une échéance';

  @override
  String get appearance => 'Apparence';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get activeTheme => 'Thème actif par défaut';

  @override
  String get language => 'Langue';

  @override
  String get about => 'À propos';

  @override
  String get version => 'Version';

  @override
  String get developedBy => 'Développé par';

  @override
  String get contact => 'Contact';

  @override
  String get timezone => 'Fuseau horaire détecté';
}
