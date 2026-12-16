import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/supabase_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/get_readiness.dart';
import '../../features/dashboard/domain/usecases/get_summary.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/dashboard/presentation/cubit/readiness_cubit.dart';
import '../../features/progress/presentation/cubit/progress_cubit.dart';
import '../../features/interview/data/datasources/interview_http_data_source.dart';
import '../../features/interview/data/datasources/interview_remote_data_source.dart';
import '../../features/interview/data/repositories/interview_repository_impl.dart';
import '../../features/interview/domain/repositories/interview_repository.dart';
import '../../features/interview/domain/usecases/get_scorecard.dart';
import '../../features/interview/domain/usecases/rate_scorecard.dart';
import '../../features/interview/domain/usecases/skip_question.dart';
import '../../features/interview/domain/usecases/start_session.dart';
import '../../features/interview/domain/usecases/submit_answer.dart';
import '../../features/interview/domain/usecases/watch_turns.dart';
import '../../features/progress/data/repositories/progress_repository_impl.dart';
import '../../features/progress/domain/repositories/progress_repository.dart';
import '../../features/progress/domain/usecases/get_progress_overview.dart';
import '../../features/progress/domain/usecases/watch_sessions.dart'
    as progress;
import '../../features/sessions/data/datasources/session_local_data_source.dart';
import '../../features/sessions/data/datasources/supabase_session_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/clear_sessions.dart';
import '../../features/settings/domain/usecases/delete_account.dart';
import '../../features/settings/domain/usecases/send_feedback.dart';
import '../../features/settings/domain/usecases/get_theme_mode.dart';
import '../../features/settings/domain/usecases/set_theme_mode.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/share/data/datasources/share_remote_data_source.dart';
import '../../features/share/data/repositories/referral_repository_impl.dart';
import '../../features/share/data/repositories/share_repository_impl.dart';
import '../../features/share/domain/entities/pending_referral.dart';
import '../../features/share/domain/repositories/referral_repository.dart';
import '../../features/share/domain/repositories/share_repository.dart';
import '../../features/share/domain/usecases/claim_pending_referral.dart';
import '../../features/share/domain/usecases/create_share.dart';
import '../../features/share/domain/usecases/revoke_share.dart';
import '../constants/supabase_constants.dart';
import '../network/api_client.dart';
import '../storage/app_preferences.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<SharedPreferences>()) return;

  await _initSupabase();

  sl.registerSingleton<SharedPreferences>(
    await SharedPreferences.getInstance(),
  );
  sl.registerLazySingleton<AppPreferences>(() => AppPreferences(sl()));

  sl.registerLazySingleton<AuthRemoteDataSource>(SupabaseAuthDataSource.new);
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<SessionLocalDataSource>(
    () => SupabaseConstants.isConfigured
        ? SupabaseSessionDataSource(Supabase.instance.client)
        : SessionLocalDataSourceStored(sl()),
  );
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl()));
  sl.registerLazySingleton<InterviewRemoteDataSource>(
    () => InterviewHttpDataSource(sl()),
  );

  sl.registerLazySingleton<ShareRemoteDataSource>(
    () => ShareHttpDataSource(sl()),
  );
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardHttpDataSource(sl()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<ProgressRepository>(
    () => ProgressRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<InterviewRepository>(
    () => InterviewRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl(), sl(), sl(), sl()),
  );

  sl.registerLazySingleton<ShareRepository>(() => ShareRepositoryImpl(sl()));
  sl.registerLazySingleton<ReferralRepository>(
    () => ReferralRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton(() => GetSummary(sl()));
  sl.registerLazySingleton(() => GetReadiness(sl()));
  sl.registerLazySingleton(() => GetProgressOverview(sl()));
  sl.registerLazySingleton(() => progress.WatchSessions(sl()));
  sl.registerLazySingleton(() => StartSession(sl()));
  sl.registerLazySingleton(() => WatchTurns(sl()));
  sl.registerLazySingleton(() => SubmitAnswer(sl()));
  sl.registerLazySingleton(() => SkipQuestion(sl()));
  sl.registerLazySingleton(() => GetScorecard(sl()));
  sl.registerLazySingleton(() => RateScorecard(sl()));
  sl.registerLazySingleton(() => GetThemeMode(sl()));
  sl.registerLazySingleton(() => SetThemeMode(sl()));
  sl.registerLazySingleton(() => ClearSessions(sl()));
  sl.registerLazySingleton(() => DeleteAccount(sl()));
  sl.registerLazySingleton(() => SendFeedback(sl()));
  sl.registerLazySingleton(() => CreateShare(sl()));
  sl.registerLazySingleton(() => RevokeShare(sl()));
  sl.registerLazySingleton(() => ClaimPendingReferral(sl()));

  sl.registerLazySingleton(() => DashboardCubit(sl()));
  sl.registerLazySingleton(() => ReadinessCubit(sl(), sl()));
  sl.registerLazySingleton(() => ProgressCubit(sl(), sl()));
  sl.registerLazySingleton(() => SettingsCubit(sl(), sl(), sl(), sl(), sl()));

  await _rememberReferralLink();
  await _forgetUnrememberedSession();
}

Future<void> _rememberReferralLink() async {
  final ref = Uri.base.queryParameters['ref'];
  if (ref == null || !PendingReferral.looksValid(ref)) return;
  await sl<ReferralRepository>().savePendingReferral(ref);
}

var _supabaseReady = false;

Future<void> _initSupabase() async {
  if (!SupabaseConstants.isConfigured || _supabaseReady) return;

  await Supabase.initialize(
    url: SupabaseConstants.url,
    publishableKey: SupabaseConstants.publishableKey,
  );
  _supabaseReady = true;
}

Future<void> _forgetUnrememberedSession() async {
  if (!SupabaseConstants.isConfigured) return;
  if (sl<AppPreferences>().rememberDevice()) return;
  if (Supabase.instance.client.auth.currentSession == null) return;

  await sl<AuthRepository>().signOut();
}

Future<void> resetDependencies() => sl.reset();
