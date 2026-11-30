enum RatingStatus { idle, sending, saved, failed }

final class ScorecardRatingState {
  const ScorecardRatingState({
    this.helpful,
    this.status = RatingStatus.idle,
    this.commented = false,
  });

  final bool? helpful;
  final RatingStatus status;
  final bool commented;

  bool get sending => status == RatingStatus.sending;

  ScorecardRatingState copyWith({
    bool? helpful,
    RatingStatus? status,
    bool? commented,
  }) {
    return ScorecardRatingState(
      helpful: helpful ?? this.helpful,
      status: status ?? this.status,
      commented: commented ?? this.commented,
    );
  }
}
