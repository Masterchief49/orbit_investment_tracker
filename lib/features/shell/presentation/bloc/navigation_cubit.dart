import 'package:flutter_bloc/flutter_bloc.dart';


class NavigationState {
  const NavigationState({
    this.tabIndex = 0,
    this.popToRootCounter = 0,
    this.popTargetTab,
  });

  final int tabIndex;
  final int popToRootCounter;
  final int? popTargetTab;
}

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(const NavigationState());

  void selectTab(int index) {
    if (index == state.tabIndex) {
      emit(
        NavigationState(
          tabIndex: index,
          popToRootCounter: state.popToRootCounter + 1,
          popTargetTab: index,
        ),
      );
    } else {
      emit(
        NavigationState(
          tabIndex: index,
          popToRootCounter: state.popToRootCounter,
        ),
      );
    }
  }

  void goToPortfolio() => selectTab(1);

  void goToCalculator() => selectTab(2);
}
