import 'package:flutter/foundation.dart';

/// Simple global reload notifier used to signal providers to refresh data
/// (e.g., when auth state changes or profile is updated).
final ValueNotifier<int> reloadCounter = ValueNotifier<int>(0);

void triggerReload() {
  reloadCounter.value = reloadCounter.value + 1;
}
