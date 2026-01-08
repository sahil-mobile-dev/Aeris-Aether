import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'logger.dart';

class AppBlocObserver extends TalkerBlocObserver {
  AppBlocObserver()
    : super(
        talker: talker,
        settings: const TalkerBlocLoggerSettings(
          printTransitions: true,
          printEventFullData: false,
          printStateFullData: false,
        ),
      );
}
