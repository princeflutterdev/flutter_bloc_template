import 'package:equatable/equatable.dart';

class ItemModel extends Equatable {
  const ItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool isCompleted;

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final userId = json['userId'];
    final rawSubtitle = json['subtitle'] as String?;

    return ItemModel(
      id: id,
      title: json['title'] as String? ?? '',
      subtitle: rawSubtitle ??
          (userId != null ? 'Todo #$id • User #$userId' : 'Todo #$id'),
      isCompleted:
          (json['completed'] as bool?) ?? (json['isCompleted'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'completed': isCompleted,
    };
  }

  ItemModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    bool? isCompleted,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, title, subtitle, isCompleted];
}
