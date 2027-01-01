import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_repository.dart';

const connectionError = 'No connection to the server. Please try again.';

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
  AuthBloc(AuthRepository repository) : super(AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        emit(AuthSuccess(await repository.login(event.email, event.password)));
      } on AuthException catch (e) {
        emit(AuthFailure(e.message));
      } catch (_) {
        emit(AuthFailure(connectionError));
      }
    });
  }
}
