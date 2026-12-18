import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/auth_repository.dart';

// --- Events ---
sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.role,
  });

  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String role;

  @override
  List<Object?> get props => [email, password, firstName, lastName, role];
}

final class AuthDemoModeRequested extends AuthEvent {
  const AuthDemoModeRequested({this.role = 'CLIENT'});
  final String role;

  @override
  List<Object?> get props => [role];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

// --- States ---
sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.errorMessage});
  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);
  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

// --- BLoC ---
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepository) : super(const AuthUnauthenticated()) {
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthDemoModeRequested>(_onDemoMode);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthRepository _authRepository;

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final session = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(session));
    } catch (e) {
      emit(AuthUnauthenticated(
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final session = await _authRepository.register(
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
        role: event.role,
      );
      emit(AuthAuthenticated(session));
    } catch (e) {
      emit(AuthUnauthenticated(
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  void _onDemoMode(
    AuthDemoModeRequested event,
    Emitter<AuthState> emit,
  ) {
    final session = _authRepository.createDemoSession(role: event.role);
    emit(AuthAuthenticated(session));
  }

  void _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) {
    _authRepository.logout();
    emit(const AuthUnauthenticated());
  }
}
