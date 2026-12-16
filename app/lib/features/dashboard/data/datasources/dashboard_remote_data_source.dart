import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/readiness.dart';
import '../../domain/entities/user_summary.dart';
import '../models/readiness_model.dart';
import '../models/user_summary_model.dart';

abstract interface class DashboardRemoteDataSource {
  Future<UserSummary> summary();

  Future<Readiness> readiness(Level level);
}

final class DashboardHttpDataSource implements DashboardRemoteDataSource {
  const DashboardHttpDataSource(this._client);

  final ApiClient _client;

  @override
  Future<UserSummary> summary() async {
    final json = await _client.getJson(ApiConstants.summary);
    return UserSummaryModel.fromJson(json);
  }

  @override
  Future<Readiness> readiness(Level level) async {
    final json = await _client.getJson(ApiConstants.readiness(level.name));
    return ReadinessModel.fromJson(json);
  }
}
