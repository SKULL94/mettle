import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/share_target.dart';
import '../../domain/usecases/create_share.dart';
import '../../domain/usecases/revoke_share.dart';
import 'share_state.dart';

final class ShareCubit extends Cubit<ShareState> {
  ShareCubit({
    required this.target,
    required CreateShare createShare,
    required RevokeShare revokeShare,
  }) : _createShare = createShare,
       _revokeShare = revokeShare,
       super(const ShareLoading());

  final ShareTarget target;
  final CreateShare _createShare;
  final RevokeShare _revokeShare;

  Future<void> load() async {
    emit(const ShareLoading());
    final result = await _createShare(target);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final data) => ShareReady(data),
      Failed(:final failure) => ShareError(failure.message),
    });
  }

  Future<bool> revoke() async {
    final current = state;
    if (current is! ShareReady) return false;

    final result = await _revokeShare(current.link.shareId);
    if (isClosed || result is! Success) return false;

    emit(const ShareRevoked());
    return true;
  }
}
