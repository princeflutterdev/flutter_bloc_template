import 'package:equatable/equatable.dart';

import '../../domain/item_model.dart';

enum HomeStatus { initial, loading, loaded, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.items = const <ItemModel>[],
    this.errorMessage,
  });

  final HomeStatus status;
  final List<ItemModel> items;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    List<ItemModel>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, items, errorMessage];
}
