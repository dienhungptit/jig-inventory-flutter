import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/jig.dart';
import '../../data/providers.dart';
import '../../data/repositories/jig_repository.dart';

class DetailState {
  final Jig jig;
  final bool isLoading;
  final String? message;
  final String? error;

  const DetailState({
    required this.jig,
    this.isLoading = false,
    this.message,
    this.error,
  });

  DetailState copyWith({
    Jig? jig,
    bool? isLoading,
    String? message,
    String? error,
  }) {
    return DetailState(
      jig: jig ?? this.jig,
      isLoading: isLoading ?? this.isLoading,
      message: message,
      error: error,
    );
  }
}

class DetailController extends StateNotifier<DetailState> {
  DetailController(this._repo, DetailState state) : super(state);

  final JigRepository _repo;

  Future<void> exportQuantity(int qty) async {
    if (qty <= 0) {
      state = state.copyWith(error: 'Số lượng phải > 0');
      return;
    }
    if (qty > state.jig.quantity) {
      state = state.copyWith(error: 'Không được xuất quá tồn');
      return;
    }
    if (state.jig.quantity == 0) {
      state = state.copyWith(error: 'Jig đã hết tồn');
      return;
    }
    state = state.copyWith(isLoading: true, error: null, message: null);
    try {
      final updated = await _repo.export(state.jig.code, qty);
      state = state.copyWith(
        jig: updated,
        isLoading: false,
        message: 'Xuất Jig thành công – còn lại: ${updated.quantity}',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Lỗi khi xuất (DB): $e',
      );
    }
  }
}

final detailControllerProvider = StateNotifierProvider.family<DetailController, DetailState, Jig>((ref, jig) {
  final repo = ref.watch(jigRepositoryProvider);
  return DetailController(repo, DetailState(jig: jig));
});

