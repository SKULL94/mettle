import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/storage/app_preferences.dart';
import '../../sessions/domain/entities/session_round.dart';

/// Opens the dashboard with [round] already chosen.
void startRound(BuildContext context, SessionRound round) {
  unawaited(sl<AppPreferences>().setRound(round.name));
  context.go(AppRoutes.dashboard);
}
