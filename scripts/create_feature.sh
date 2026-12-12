#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <feature_name>"
  echo "Example: $0 user_profile"
  exit 1
fi

FEATURE="$1"

if [[ ! "$FEATURE" =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "Error: feature_name must be snake_case (lowercase letters, digits, underscores)."
  exit 1
fi

# Convert snake_case to PascalCase
PASCAL="$(echo "$FEATURE" | awk -F'_' '{for(i=1;i<=NF;i++) printf toupper(substr($i,1,1)) substr($i,2)}')"

BASE_DIR="lib/features/${FEATURE}"

if [[ -d "$BASE_DIR" ]]; then
  echo "Error: feature directory '$BASE_DIR' already exists."
  exit 1
fi

mkdir -p "${BASE_DIR}/data" "${BASE_DIR}/domain" "${BASE_DIR}/presentation/bloc"

cat <<EOF > "${BASE_DIR}/domain/${FEATURE}_model.dart"
import 'package:equatable/equatable.dart';

class ${PASCAL}Model extends Equatable {
  const ${PASCAL}Model({
    required this.id,
  });

  final String id;

  factory ${PASCAL}Model.fromJson(Map<String, dynamic> json) {
    return ${PASCAL}Model(
      id: json['id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
    };
  }

  ${PASCAL}Model copyWith({
    String? id,
  }) {
    return ${PASCAL}Model(
      id: id ?? this.id,
    );
  }

  @override
  List<Object?> get props => <Object?>[id];
}
EOF

cat <<EOF > "${BASE_DIR}/data/${FEATURE}_repository.dart"
import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/${FEATURE}_model.dart';

class ${PASCAL}Repository {
  ${PASCAL}Repository(this._dio);

  // ignore: unused_field
  final Dio _dio;

  Future<List<${PASCAL}Model>> fetchAll() async {
    try {
      // TODO: Replace with live endpoint.
      return const <${PASCAL}Model>[];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/bloc/${FEATURE}_event.dart"
import 'package:equatable/equatable.dart';

sealed class ${PASCAL}Event extends Equatable {
  const ${PASCAL}Event();

  @override
  List<Object?> get props => const <Object?>[];
}

final class ${PASCAL}Requested extends ${PASCAL}Event {
  const ${PASCAL}Requested();
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/bloc/${FEATURE}_state.dart"
import 'package:equatable/equatable.dart';

import '../../domain/${FEATURE}_model.dart';

enum ${PASCAL}Status { initial, loading, loaded, failure }

class ${PASCAL}State extends Equatable {
  const ${PASCAL}State({
    this.status = ${PASCAL}Status.initial,
    this.items = const <${PASCAL}Model>[],
    this.errorMessage,
  });

  final ${PASCAL}Status status;
  final List<${PASCAL}Model> items;
  final String? errorMessage;

  ${PASCAL}State copyWith({
    ${PASCAL}Status? status,
    List<${PASCAL}Model>? items,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ${PASCAL}State(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, items, errorMessage];
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/bloc/${FEATURE}_bloc.dart"
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/${FEATURE}_repository.dart';
import '${FEATURE}_event.dart';
import '${FEATURE}_state.dart';

class ${PASCAL}Bloc extends Bloc<${PASCAL}Event, ${PASCAL}State> {
  ${PASCAL}Bloc(this._repository) : super(const ${PASCAL}State()) {
    on<${PASCAL}Requested>(_onRequested);
  }

  final ${PASCAL}Repository _repository;

  Future<void> _onRequested(
    ${PASCAL}Requested event,
    Emitter<${PASCAL}State> emit,
  ) async {
    emit(state.copyWith(status: ${PASCAL}Status.loading, clearError: true));
    try {
      final items = await _repository.fetchAll();
      if (isClosed) return;
      emit(state.copyWith(status: ${PASCAL}Status.loaded, items: items));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: ${PASCAL}Status.failure, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ${PASCAL}Status.failure,
          errorMessage: 'An unexpected error occurred.',
        ),
      );
    }
  }
}
EOF

cat <<EOF > "${BASE_DIR}/presentation/${FEATURE}_screen.dart"
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/${FEATURE}_repository.dart';
import 'bloc/${FEATURE}_bloc.dart';
import 'bloc/${FEATURE}_event.dart';
import 'bloc/${FEATURE}_state.dart';

class ${PASCAL}Screen extends StatelessWidget {
  const ${PASCAL}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<${PASCAL}Bloc>(
      create: (BuildContext context) => ${PASCAL}Bloc(
        context.read<${PASCAL}Repository>(),
      )..add(const ${PASCAL}Requested()),
      child: Scaffold(
        appBar: AppBar(title: const Text('${PASCAL}')),
        body: BlocBuilder<${PASCAL}Bloc, ${PASCAL}State>(
          builder: (BuildContext context, ${PASCAL}State state) {
            if (state.status == ${PASCAL}Status.loading ||
                state.status == ${PASCAL}Status.initial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == ${PASCAL}Status.failure) {
              return Center(child: Text(state.errorMessage ?? 'Error'));
            }
            return ListView.builder(
              itemCount: state.items.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(title: Text(state.items[index].id));
              },
            );
          },
        ),
      ),
    );
  }
}
EOF

echo "Scaffolded feature '${FEATURE}' at ${BASE_DIR}"
