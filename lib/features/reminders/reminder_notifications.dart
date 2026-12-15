import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/database/pocket_database.dart';
import '../../core/widgets/pocket_logo.dart';
import '../expenses/expense_repository.dart';
import 'reminder_repository.dart';
import 'reminder_messages.dart';

enum NotificationAccess { granted, inexact, denied }

class ReminderNotifications {
  ReminderNotifications._();

  static ReminderNotifications instance = ReminderNotifications.disabled();

  bool showOnLockScreen = true;

  bool get canHideOnLockScreen => false;

  factory ReminderNotifications.disabled() => ReminderNotifications._();

  factory ReminderNotifications.device() => _DeviceNotifications();

  Future<void> init() async {}

  Future<void> sync(List<Reminder> reminders) async {}

  Future<NotificationAccess> access() async => NotificationAccess.granted;

  Future<bool> requestPermission() async => true;

  Future<void> requestExact() async {}
}

class _DeviceNotifications extends ReminderNotifications {
  _DeviceNotifications() : super._();

  @override
  bool get canHideOnLockScreen => Platform.isAndroid;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Future<void> _queue = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  AndroidBitmap<Object>? _largeIcon;
  bool _largeIconLoaded = false;

  Future<NotificationDetails> _detailsFor(ReminderMessage message) async {
    if (!_largeIconLoaded) {
      _largeIconLoaded = true;
      try {
        _largeIcon = ByteArrayAndroidBitmap(await pocketLogoPng(192));
      } catch (_) {}
    }
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders',
        'Recordatorios',
        channelDescription: 'Avisos de tus recordatorios guardados en Pocket.',
        importance: Importance.high,
        priority: Priority.high,
        visibility: showOnLockScreen
            ? NotificationVisibility.public
            : NotificationVisibility.private,
        color: const Color(0xFFFF8A3D),
        largeIcon: _largeIcon,
        styleInformation: BigTextStyleInformation(message.body),
        ticker: message.title,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  @override
  Future<void> init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<void> sync(List<Reminder> reminders) {
    final next = _queue.then((_) => _sync(reminders)).catchError((Object _) {});
    _queue = next;
    return next;
  }

  Future<void> _sync(List<Reminder> reminders) async {
    await init();
    await _plugin.cancelAllPendingNotifications();
    final alerts = ReminderSchedule.alerts(
      reminders,
      limit: Platform.isIOS ? 60 : 300,
    );
    if (alerts.isEmpty) return;
    final exact = Platform.isAndroid
        ? (await _android?.canScheduleExactNotifications() ?? false)
        : true;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (var i = 0; i < alerts.length; i++) {
      final alert = alerts[i];
      final message = reminderMessage(alert);
      await _plugin.zonedSchedule(
        id: i,
        title: message.title,
        body: message.body,
        scheduledDate: tz.TZDateTime.from(alert.fireAt, tz.local),
        notificationDetails: await _detailsFor(message),
        androidScheduleMode: mode,
      );
    }
  }

  @override
  Future<NotificationAccess> access() async {
    await init();
    if (Platform.isAndroid) {
      final android = _android;
      if (android == null) return NotificationAccess.granted;
      if (await android.areNotificationsEnabled() == false) {
        return NotificationAccess.denied;
      }
      if (await android.canScheduleExactNotifications() == false) {
        return NotificationAccess.inexact;
      }
      return NotificationAccess.granted;
    }
    final options = await _ios?.checkPermissions();
    return options == null || options.isEnabled
        ? NotificationAccess.granted
        : NotificationAccess.denied;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    if (Platform.isAndroid) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        ) ??
        false;
  }

  @override
  Future<void> requestExact() async {
    await init();
    if (Platform.isAndroid) await _android?.requestExactAlarmsPermission();
  }
}

class ReminderSync extends StatefulWidget {
  const ReminderSync({super.key, required this.database, required this.child});

  final PocketDatabase database;
  final Widget child;

  @override
  State<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<ReminderSync>
    with WidgetsBindingObserver {
  StreamSubscription<List<Reminder>>? _subscription;
  List<Reminder>? _latest;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshExpenses();
    _subscription = ReminderRepository(widget.database)
        .watchAll()
        .listen((reminders) {
          _latest = reminders;
          ReminderNotifications.instance.sync(reminders);
        }, onError: (Object _) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshExpenses();
    final latest = _latest;
    if (state == AppLifecycleState.resumed && latest != null) {
      ReminderNotifications.instance.sync(latest);
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (mounted && identical(_latest, latest)) {
          ReminderNotifications.instance.sync(latest);
        }
      });
    }
  }

  Future<void> _refreshExpenses() async {
    try {
      await ExpenseRepository(widget.database).refresh();
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
