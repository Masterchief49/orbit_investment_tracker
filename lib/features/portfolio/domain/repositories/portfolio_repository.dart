import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/portfolio_holdings.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/scheme_detail.dart';

abstract interface class PortfolioRepository {
  Future<({PortfolioHoldings? holdings, Failure? failure})>
  getPortfolioHoldings();

  Future<({SchemeDetail? detail, Failure? failure})> getSchemeDetail({
    required String schemeCode,
    required String folioNumber,
  });
}
