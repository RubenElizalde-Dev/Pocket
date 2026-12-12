import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'authenticator.dart';

class AppLockController extends ChangeNotifier with WidgetsBindingObserver {
  AppLockController({
    Authenticator? authenticator,
    this.backgroundGrace = const Duration(seconds: 30),
    this.idleTimeout = const Duration(minutes: 1),
  }) : _authenticator = authenticator ?? DeviceAuthenticator() {
    WidgetsBinding.instance.addObserver(this);
  }

  final Authenticator _authenticator;
  final Duration backgroundGrace;
  final Duration idleTimeout;

  bool _armed = false;
  bool _locked = false;
  bool _obscured = false;
  bool _authenticating = false;
  bool _failed = false;
  DateTime? _backgroundedAt;
  Timer? _idleTimer;

  bool get locked => _locked;
  bool get obscured => _obscured;
  bool get authenticating => _authenticating;
  bool get failed => _failed;

  Future<void> arm() async {
    if (_armed) return;
    _armed = true;
    if (await _authenticator.isAvailable()) {
      _lock();
    } else {
      _armed = false;
    }
  }

  void registerActivity() {
    if (!_armed || _locked) return;
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, _lock);
  }

  Future<void> unlock() async {
    if (!_locked || _authenticating) return;
    _authenticating = true;
    _failed = false;
    notifyListeners();
    final result = await _authenticator.authenticate();
    _authenticating = false;
    switch (result) {
      case AuthResult.success:
        _locked = false;
        _obscured = false;
        registerActivity();
      case AuthResult.unavailable:
        _locked = false;
        _obscured = false;
        _armed = false;
        _idleTimer?.cancel();
      case AuthResult.failed:
        _failed = true;
    }
    notifyListeners();
  }

  void _lock() {
    if (!_armed || _locked) return;
    _idleTimer?.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    _locked = true;
    _failed = false;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_armed || _authenticating) return;
    switch (state) {
      case AppLifecycleState.inactive:
        _setObscured(true);
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _setObscured(true);
        _idleTimer?.cancel();
        _backgroundedAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (since != null &&
            DateTime.now().difference(since) >= backgroundGrace) {
          _lock();
        } else {
          registerActivity();
        }
        _setObscured(false);
      case AppLifecycleState.detached:
        break;
    }
  }

  void _setObscured(bool value) {
    if (_obscured == value) return;
    _obscured = value;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    super.dispose();
  }
}
