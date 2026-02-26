import 'credit_factor_model.dart';

class CreditScoreData {
  final String userName;
  final int score;
  final String reportMonth;
  final String nextReportDate;
  final List<CreditFactor> factors;
  final int totalFactors;

  const CreditScoreData({
    required this.userName,
    required this.score,
    required this.reportMonth,
    required this.nextReportDate,
    required this.factors,
    required this.totalFactors,
  });

  factory CreditScoreData.fromJson(Map<String, dynamic> json) {
    return CreditScoreData(
      userName: json['userName'] as String,
      score: json['score'] as int,
      reportMonth: json['reportMonth'] as String,
      nextReportDate: json['nextReportDate'] as String,
      totalFactors: json['totalFactors'] as int,
      factors: (json['factors'] as List<dynamic>)
          .map((f) => CreditFactor.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'userName': userName,
    'score': score,
    'reportMonth': reportMonth,
    'nextReportDate': nextReportDate,
    'totalFactors': totalFactors,
    'factors': factors.map((f) => f.toJson()).toList(),
  };
}
