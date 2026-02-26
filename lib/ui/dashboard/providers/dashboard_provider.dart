import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/credit_score_model.dart';
import '../../../data/services/mock_api_service.dart';
import '../../../auth/providers/auth_provider.dart';

enum DashboardStatus { initial, loading, loaded, empty, error }

@immutable
class DashboardState {
  final DashboardStatus status;
  final CreditScoreData? data;
  final String? errorMessage;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.data,
    this.errorMessage,
  });

  DashboardState copyWith({
    DashboardStatus? status,
    CreditScoreData? data,
    String? errorMessage,
  }) {
    return DashboardState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final MockApiService _apiService;
  final Ref _ref;

  DashboardNotifier(this._ref, {MockApiService? apiService})
    : _apiService = apiService ?? MockApiService(),
      super(const DashboardState());

  Future<void> fetchDashboard() async {
    state = state.copyWith(status: DashboardStatus.loading);

    final authState = _ref.read(authProvider);
    final token = authState.token;

    if (token == null || token.isEmpty) {
      await _ref.read(authProvider.notifier).logout();
      return;
    }

    try {
      final data = await _apiService.fetchDashboard(token);
      if (data.factors.isEmpty) {
        state = const DashboardState(status: DashboardStatus.empty);
      } else {
        state = DashboardState(status: DashboardStatus.loaded, data: data);
      }
    } on UnauthorizedException {
      // 401 → force logout and clear token
      await _ref.read(authProvider.notifier).logout();
    } on ApiException catch (e) {
      state = DashboardState(
        status: DashboardStatus.error,
        errorMessage: e.message,
      );
    } catch (e) {
      state = DashboardState(
        status: DashboardStatus.error,
        errorMessage: 'Failed to load dashboard. Please try again.',
      );
    }
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
      return DashboardNotifier(ref);
    });
