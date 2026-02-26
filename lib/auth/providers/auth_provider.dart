import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/auth_models.dart';
import '../../data/services/mock_api_service.dart';
import '../../data/services/secure_storage_service.dart';

enum AuthStatus {
  initial,
  loading,
  otpSent,
  authenticated,
  unauthenticated,
  error,
}

@immutable
class AuthState {
  final AuthStatus status;
  final String? token;
  final String? identifier;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.token,
    this.identifier,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    String? identifier,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      token: token ?? this.token,
      identifier: identifier ?? this.identifier,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final MockApiService _apiService;
  final SecureStorageService _storageService;

  AuthNotifier({
    MockApiService? apiService,
    SecureStorageService? storageService,
  }) : _apiService = apiService ?? MockApiService(),
       _storageService = storageService ?? SecureStorageService(),
       super(const AuthState());

  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final token = await _storageService.getToken();
      if (token != null && token.isNotEmpty) {
        state = AuthState(status: AuthStatus.authenticated, token: token);
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> sendOtp(String identifier) async {
    state = state.copyWith(status: AuthStatus.loading, identifier: identifier);
    try {
      await _apiService.sendOtp(OtpRequest(identifier: identifier));
      state = state.copyWith(
        status: AuthStatus.otpSent,
        identifier: identifier,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Failed to send OTP. Please try again.',
      );
    }
  }

  Future<void> verifyOtp(String otp) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final identifier = state.identifier ?? '';
      final response = await _apiService.verifyOtp(identifier, otp);
      await _storageService.saveToken(response.token);
      state = AuthState(
        status: AuthStatus.authenticated,
        token: response.token,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: AuthStatus.error, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Verification failed. Please try again.',
      );
    }
  }

  void returnToOtpInput() {
    state = state.copyWith(status: AuthStatus.otpSent, errorMessage: null);
  }

  Future<void> logout() async {
    await _storageService.clearAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
