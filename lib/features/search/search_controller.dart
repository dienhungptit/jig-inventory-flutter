import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/jig.dart';
import '../../data/providers.dart';
import '../../data/repositories/jig_repository.dart';

class SearchState {
  final bool isLoading;
  final Jig? result;
  final String? message;
  final String? error;
  final String? lastScanned;

  const SearchState({
    this.isLoading = false,
    this.result,
    this.message,
    this.error,
    this.lastScanned,
  });

  SearchState copyWith({
    bool? isLoading,
    Jig? result,
    String? message,
    String? error,
    String? lastScanned,
  }) {
    return SearchState(
      isLoading: isLoading ?? this.isLoading,
      result: result ?? this.result,
      message: message,
      error: error,
      lastScanned: lastScanned ?? this.lastScanned,
    );
  }
}

class SearchController extends StateNotifier<SearchState> {
  SearchController(this._repo) : super(const SearchState());

  final JigRepository _repo;

  Future<Jig?> searchByCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(error: 'Vui lòng nhập hoặc quét code Jig.');
      return null;
    }
    state = state.copyWith(
      isLoading: true,
      error: null,
      message: null,
      result: null,
    );
    try {
      final result = await _repo.findByCode(trimmed);
      if (result == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Không tìm thấy Jig với code: $trimmed',
        );
        return null;
      }
      state = state.copyWith(
        isLoading: false,
        result: result,
        message: 'Đã tìm thấy ${result.name}',
      );
      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Lỗi tìm kiếm (DB): $e',
      );
      return null;
    }
  }

  void setLastScanned(String code) {
    state = state.copyWith(lastScanned: code);
  }
}

final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>((ref) {
  final repo = ref.watch(jigRepositoryProvider);
  return SearchController(repo);
});

