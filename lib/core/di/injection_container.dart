import 'package:get_it/get_it.dart';
import 'package:orbit_investment_tracker/core/network/api_client.dart';
import 'package:orbit_investment_tracker/core/network/mock_api_interceptor.dart';
import 'package:orbit_investment_tracker/core/security/encrypted_cache_service.dart';
import 'package:orbit_investment_tracker/core/security/secure_storage_service.dart';
import 'package:orbit_investment_tracker/core/theme/theme_cubit.dart';
import 'package:orbit_investment_tracker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:orbit_investment_tracker/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:orbit_investment_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:orbit_investment_tracker/features/auth/domain/usecases/auth_usecases.dart';
import 'package:orbit_investment_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:orbit_investment_tracker/features/calculator/presentation/bloc/calculator_cubit.dart';
import 'package:orbit_investment_tracker/features/home/data/repositories/home_repository_impl.dart';
import 'package:orbit_investment_tracker/features/home/domain/repositories/home_repository.dart';
import 'package:orbit_investment_tracker/features/home/domain/usecases/home_usecases.dart';
import 'package:orbit_investment_tracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:orbit_investment_tracker/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:orbit_investment_tracker/features/portfolio/domain/usecases/portfolio_usecases.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:orbit_investment_tracker/features/portfolio/presentation/bloc/scheme_detail_bloc.dart';
import 'package:orbit_investment_tracker/features/shell/presentation/bloc/navigation_cubit.dart';
import 'package:orbit_investment_tracker/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:orbit_investment_tracker/features/transactions/domain/usecases/transaction_usecases.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/bloc/transaction_detail_bloc.dart';
import 'package:orbit_investment_tracker/features/transactions/presentation/bloc/transaction_history_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core security & network
  sl.registerLazySingleton<SecureStorageService>(SecureStorageService.new);
  sl.registerLazySingleton<EncryptedCacheService>(
    () => EncryptedCacheService(sl<SecureStorageService>()),
  );
  sl.registerLazySingleton<MockNetworkController>(MockNetworkController.new);
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: sl<SecureStorageService>(),
      mockController: sl<MockNetworkController>(),
    ),
  );

  try {
    await sl<EncryptedCacheService>().init();
  } catch (_) {}

  // authentication
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      secureStorage: sl<SecureStorageService>(),
      encryptedCache: sl<EncryptedCacheService>(),
    ),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(
    () => GetActiveSessionUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()));
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl<LoginUseCase>(),
      getActiveSessionUseCase: sl<GetActiveSessionUseCase>(),
      logoutUseCase: sl<LogoutUseCase>(),
    ),
  );

  //home
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(
      apiClient: sl<ApiClient>(),
      encryptedCache: sl<EncryptedCacheService>(),
    ),
  );
  sl.registerLazySingleton(
    () => GetPortfolioDashboardUseCase(sl<HomeRepository>()),
  );
  sl.registerLazySingleton(() => GetActiveSipsUseCase(sl<HomeRepository>()));
  sl.registerFactory(
    () => HomeBloc(
      getDashboard: sl<GetPortfolioDashboardUseCase>(),
      getActiveSips: sl<GetActiveSipsUseCase>(),
      getTransactions: sl<GetTransactionsUseCase>(),
    ),
  );

  // transactuons
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      apiClient: sl<ApiClient>(),
      encryptedCache: sl<EncryptedCacheService>(),
    ),
  );
  sl.registerLazySingleton(
    () => GetTransactionsUseCase(sl<TransactionRepository>()),
  );
  sl.registerLazySingleton(
    () => GetTransactionDetailUseCase(sl<TransactionRepository>()),
  );
  sl.registerFactory(
    () => TransactionHistoryBloc(sl<GetTransactionsUseCase>()),
  );
  sl.registerFactory(
    () => TransactionDetailBloc(sl<GetTransactionDetailUseCase>()),
  );

  // portfolio
  sl.registerLazySingleton<PortfolioRepository>(
    () => PortfolioRepositoryImpl(
      apiClient: sl<ApiClient>(),
      encryptedCache: sl<EncryptedCacheService>(),
    ),
  );
  sl.registerLazySingleton(
    () => GetPortfolioHoldingsUseCase(sl<PortfolioRepository>()),
  );
  sl.registerLazySingleton(
    () => GetSchemeDetailUseCase(sl<PortfolioRepository>()),
  );
  sl.registerFactory(() => PortfolioBloc(sl<GetPortfolioHoldingsUseCase>()));
  sl.registerFactory(() => SchemeDetailBloc(sl<GetSchemeDetailUseCase>()));

  // calculator
  sl.registerFactory(NavigationCubit.new);
  sl.registerFactory(ThemeCubit.new);
  sl.registerFactory(CalculatorCubit.new);
}
