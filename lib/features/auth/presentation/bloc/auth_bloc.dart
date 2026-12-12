import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepository) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginSubmitted>(_onAuthLoginSubmitted);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  final AuthRepository _authRepository;

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.restoreSession();
      if (isClosed) return;
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(AuthFailure(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const AuthFailure('Unable to restore your session.'));
    }
  }

  Future<void> _onAuthLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      if (isClosed) return;
      emit(AuthAuthenticated(user));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(AuthFailure(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const AuthFailure('Sign in failed. Please try again.'));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepository.logout();
      if (isClosed) return;
      emit(const AuthUnauthenticated());
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(AuthFailure(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const AuthFailure('Unable to sign out. Please try again.'));
    }
  }
}
