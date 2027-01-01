import 'package:app/auth/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginRequested {
  LoginRequested(this.email, this.password);
  final String email, password;
}

sealed class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  AuthSuccess(this.token);
  final String token;
}

class AuthFailure extends AuthState {
  AuthFailure(this.message);
  final String message;
}

class AuthBloc extends Bloc<LoginRequested, AuthState> {
  AuthBloc(AuthRepository authRepository) : super(AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final token = await authRepository.login(event.email, event.password);
        emit(AuthSuccess(token));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });
  }
}
