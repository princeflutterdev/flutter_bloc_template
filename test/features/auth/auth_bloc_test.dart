import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc_template/core/network/api_exception.dart';
import 'package:flutter_bloc_template/core/storage/token_storage.dart';
import 'package:flutter_bloc_template/features/auth/data/auth_repository.dart';
import 'package:flutter_bloc_template/features/auth/domain/auth_user.dart';
import 'package:flutter_bloc_template/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_bloc_template/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_bloc_template/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({
    this.sessionUser,
    this.loginResult,
    this.loginError,
  }) : super(Dio(), TokenStorage());

  final AuthUser? sessionUser;
  final AuthUser? loginResult;
  final Object? loginError;
  bool logoutCalled = false;

  @override
  Future<AuthUser?> restoreSession() async => sessionUser;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final error = loginError;
    if (error != null) {
      throw error;
    }
    return loginResult ??
        AuthUser(id: '1', email: email, name: 'Test User');
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
  }
}

void main() {
  const testUser = AuthUser(
    id: 'user-1',
    email: 'user@example.com',
    name: 'Test User',
  );

  group('AuthBloc', () {
    test('initial state is AuthInitial', () {
      final bloc = AuthBloc(_FakeAuthRepository());
      expect(bloc.state, const AuthInitial());
      addTearDown(bloc.close);
    });

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthUnauthenticated] when no session exists',
      build: () => AuthBloc(_FakeAuthRepository()),
      act: (AuthBloc bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => const <AuthState>[
        AuthLoading(),
        AuthUnauthenticated(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] when a session exists',
      build: () => AuthBloc(_FakeAuthRepository(sessionUser: testUser)),
      act: (AuthBloc bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => const <AuthState>[
        AuthLoading(),
        AuthAuthenticated(testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] on successful login',
      build: () => AuthBloc(_FakeAuthRepository(loginResult: testUser)),
      act: (AuthBloc bloc) => bloc.add(
        const AuthLoginSubmitted(
          email: 'user@example.com',
          password: 'password123',
        ),
      ),
      expect: () => const <AuthState>[
        AuthLoading(),
        AuthAuthenticated(testUser),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] on failed login',
      build: () => AuthBloc(
        _FakeAuthRepository(
          loginError: const ApiException(
            message: 'Invalid credentials',
            statusCode: 401,
          ),
        ),
      ),
      act: (AuthBloc bloc) => bloc.add(
        const AuthLoginSubmitted(
          email: 'user@example.com',
          password: 'wrong',
        ),
      ),
      expect: () => const <AuthState>[
        AuthLoading(),
        AuthFailure('Invalid credentials'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthUnauthenticated] on logout',
      build: () => AuthBloc(_FakeAuthRepository(sessionUser: testUser)),
      act: (AuthBloc bloc) => bloc.add(const AuthLogoutRequested()),
      expect: () => const <AuthState>[
        AuthLoading(),
        AuthUnauthenticated(),
      ],
    );
  });
}
