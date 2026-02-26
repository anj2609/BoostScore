import 'dart:math';
import '../models/auth_models.dart';
import '../models/credit_score_model.dart';
import '../models/credit_factor_model.dart';

class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException([this.message = 'Unauthorized']);
  @override
  String toString() => 'UnauthorizedException: $message';
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});
  @override
  String toString() => 'ApiException($statusCode): $message';
}

class MockApiService {
  static const String _validOtp = '123456';
  static const String _mockToken =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiIxMjM0NTY3ODkwIiwibmFtZSI6InNoYXNoYW5rIG1ha2thciIsImlhdCI6MTcwOTAwMDAwMH0.mock_signature';
  Future<OtpResponse> sendOtp(OtpRequest request) async {
    await _simulateDelay();

    if (request.identifier.isEmpty) {
      throw const ApiException('Identifier is required', statusCode: 400);
    }

    return const OtpResponse(success: true, message: 'OTP sent successfully');
  }

  Future<TokenResponse> verifyOtp(String identifier, String otp) async {
    await _simulateDelay();

    if (otp != _validOtp) {
      throw const ApiException(
        'Invalid OTP. Please try again.',
        statusCode: 400,
      );
    }

    return TokenResponse(
      token: _mockToken,
      user: const User(
        id: '1234567890',
        name: 'shashank makkar',
        email: 'shashank@example.com',
      ),
    );
  }

  Future<CreditScoreData> getCreditScore(String token) async {
    await _simulateDelay();

    if (token != _mockToken) {
      throw const UnauthorizedException('Invalid token');
    }

    return CreditScoreData(
      score: 748,
      lastUpdated: DateTime.now().subtract(const Duration(days: 7)),
      factors: [
        CreditFactor(
          name: 'CREDIT MIX',
          value: '11%',
          status: 'average',
          description: '2 types of credit',
        ),
        CreditFactor(
          name: 'CREDIT AGE',
          value: '2 years',
          status: 'excellent',
          description: 'Good history',
        ),
        CreditFactor(
          name: 'TOTAL ACCOUNTS',
          status: 'good',
          value: '12',
          description: 'Active accounts',
        ),
      ],
    );
  }

  Future<void> _simulateDelay({int milliseconds = 800}) async {
    final delay = milliseconds + Random().nextInt(400);
    await Future.delayed(Duration(milliseconds: delay));
  }
}
