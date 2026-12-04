import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/features/auth/domain/entities/auth_session.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.investorId,
    required super.investorName,
    required super.token,
    required this.expiresAt,
  });

  final DateTime expiresAt;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final token = json['accessToken']?.toString();
    final investor = json['investor'];
    final expiresIn = (json['expiresInSeconds'] as num?)?.toInt() ?? 86400;

    if (token == null || token.isEmpty || investor is! Map) {
      throw const ParseException('Invalid authentication response');
    }

    final investorId = investor['investorId']?.toString() ?? '';
    final investorName = investor['name']?.toString() ?? 'Investor';

    if (investorId.isEmpty) {
      throw const ParseException('Missing investor identifier');
    }

    return AuthSessionModel(
      investorId: investorId,
      investorName: investorName,
      token: token,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }
}
