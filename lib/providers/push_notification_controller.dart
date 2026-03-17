import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'auth_provider.dart';
import 'order_provider.dart';

class PushNotificationController with ChangeNotifier {
  bool _ready = false;
  bool _initializing = false;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;

  String? _uid;

  Future<void> _ensureReady() async {
    if (_ready || _initializing) return;
    _initializing = true;

    try {
      try {
        await Firebase.initializeApp();
      } catch (_) {
        // Firebase might already be initialized, or not configured on this platform.
      }

      await FirebaseMessaging.instance.requestPermission();

      _onMessageSub = FirebaseMessaging.onMessage.listen(_handleMessage);
      _onMessageOpenedSub =
          FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);

      _ready = true;
    } catch (e) {
      debugPrint('Push notifications not available: $e');
      _ready = false;
    } finally {
      _initializing = false;
    }
  }

  void sync(AuthProvider auth, OrderProvider orders) {
    if (!auth.isAuthenticated) {
      _teardown();
      return;
    }

    unawaited(_setupForUser(auth, orders));
  }

  Future<void> _setupForUser(AuthProvider auth, OrderProvider orders) async {
    await _ensureReady();
    if (!_ready) return;
    if (!auth.isAuthenticated) return;

    final nextUid = auth.user!.uid;
    final nextIsAdmin = auth.isAdmin;

    // Handle user change.
    if (_uid != null && _uid != nextUid) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic('user_$_uid');
      } catch (_) {}
    }

    _uid = nextUid;

    try {
      await FirebaseMessaging.instance.subscribeToTopic('user_$nextUid');
      if (nextIsAdmin) {
        await FirebaseMessaging.instance.subscribeToTopic('admins');
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic('admins');
      }
    } catch (e) {
      debugPrint('Topic subscribe failed: $e');
    }

    // Foreground refresh hook: if a notification arrives, reload orders.
    // (Also works when app opened from notification via onMessageOpenedApp.)
    void refreshIfNeeded(RemoteMessage msg) {
      final type = msg.data['type']?.toString();
      if (type == 'order_created' ||
          type == 'order_cancelled' ||
          type == 'order_status') {
        unawaited(orders.fetchOrders(force: true));
      }
    }

    // Bind refresh function for this sync call (avoids capturing stale provider).
    _refresh = refreshIfNeeded;
  }

  void Function(RemoteMessage msg)? _refresh;

  void _handleMessage(RemoteMessage message) {
    _refresh?.call(message);
  }

  void _teardown() {
    _uid = null;
    _refresh = null;

    _onMessageSub?.cancel();
    _onMessageSub = null;
    _onMessageOpenedSub?.cancel();
    _onMessageOpenedSub = null;

    _ready = false;
    _initializing = false;
  }
}
