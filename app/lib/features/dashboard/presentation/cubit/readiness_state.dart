import '../../domain/entities/readiness.dart';
import '../../domain/entities/user_summary.dart';

sealed class ReadinessState {
  const ReadinessState(this.level);

  /// The level chosen on the dashboard, for both rounds.
  final Level level;

  Readiness? get readiness => null;
}

final class ReadinessLoading extends ReadinessState {
  const ReadinessLoading(super.level, {this.readiness});

  /// The last result, which may be for another level.
  @override
  final Readiness? readiness;
}

final class ReadinessLoaded extends ReadinessState {
  const ReadinessLoaded(super.level, this.readiness);

  @override
  final Readiness readiness;
}

final class ReadinessFailed extends ReadinessState {
  const ReadinessFailed(super.level);
}
