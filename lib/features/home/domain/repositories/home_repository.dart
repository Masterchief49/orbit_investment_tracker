import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/active_sip.dart';
import 'package:orbit_investment_tracker/features/home/domain/entities/portfolio_dashboard.dart';

abstract interface class HomeRepository {
  Future<({PortfolioDashboard? data, Failure? failure})> getPortfolioDashboard();
  Future<({ActiveSipsSummary? data, Failure? failure})> getActiveSips();
}
