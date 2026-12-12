import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class HomeItemsRequested extends HomeEvent {
  const HomeItemsRequested();
}

final class HomeItemsRefreshed extends HomeEvent {
  const HomeItemsRefreshed();
}

final class HomeItemToggled extends HomeEvent {
  const HomeItemToggled(this.id);

  final String id;

  @override
  List<Object?> get props => <Object?>[id];
}
