import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}

final class HomeRetrySummaryRequested extends HomeEvent {
  const HomeRetrySummaryRequested();
}

final class HomeRetrySipsRequested extends HomeEvent {
  const HomeRetrySipsRequested();
}

final class HomeRetryTransactionsRequested extends HomeEvent {
  const HomeRetryTransactionsRequested();
}

final class HomePrivacyMaskToggled extends HomeEvent {
  const HomePrivacyMaskToggled();
}
