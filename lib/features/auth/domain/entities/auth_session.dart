import 'package:equatable/equatable.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.investorId,
    required this.investorName,
    required this.token,
  });

  final String investorId;
  final String investorName;
  final String token;

  @override
  List<Object?> get props => [investorId, investorName, token];
}
