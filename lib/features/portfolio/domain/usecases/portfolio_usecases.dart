import 'package:orbit_investment_tracker/core/error/failures.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/portfolio_holdings.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/entities/scheme_detail.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/repositories/portfolio_repository.dart';

class GetPortfolioHoldingsUseCase {
  const GetPortfolioHoldingsUseCase(this._repository);
  final PortfolioRepository _repository;

  Future<({PortfolioHoldings? holdings, Failure? failure})> call() =>
      _repository.getPortfolioHoldings();
}

class GetSchemeDetailUseCase {
  const GetSchemeDetailUseCase(this._repository);
  final PortfolioRepository _repository;

  Future<({SchemeDetail? detail, Failure? failure})> call({
    required String schemeCode,
    required String folioNumber,
  }) => _repository.getSchemeDetail(
    schemeCode: schemeCode,
    folioNumber: folioNumber,
  );
}
