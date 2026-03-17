import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Helper to access the navigator from non-widget code (e.g., providers).
NavigatorState? get navigator => appNavigatorKey.currentState;
