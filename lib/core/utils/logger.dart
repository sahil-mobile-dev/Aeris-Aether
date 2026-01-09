import 'package:talker_flutter/talker_flutter.dart';
import 'package:flutter/foundation.dart';

final talker = TalkerFlutter.init(
  settings: TalkerSettings(
    maxHistoryItems: 1000,
    useConsoleLogs: kDebugMode,
    useHistory: kDebugMode,
    enabled: kDebugMode,
  ),
);
