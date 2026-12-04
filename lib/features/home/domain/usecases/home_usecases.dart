import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';
import 'package:orbit_investment_tracker/features/home/domain/repositories/home_repository.dart';

class GetPortfolioDashboardUseCase {
  const GetPortfolioDashboardUseCase(this._repository);
  final HomeRepository _repository;

  Future<({PortfolioDashboard? data, Failure? failure})> call() =>
      _repository.getPortfolioDashboard();
}

class GetActiveSipsUseCase {
  const GetActiveSipsUseCase(this._repository);
  final HomeRepository _repository;

  Future<({ActiveSipsSummary? data, Failure? failure})> call() =>
      _repository.getActiveSips();
}
