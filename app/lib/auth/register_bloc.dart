import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_bloc.dart' show connectionError;
import 'auth_repository.dart';

class RegisterRequested {
  RegisterRequested(this.data);
  final Map<String, String> data;
}

sealed class RegisterState {}

class RegisterInitial extends RegisterState {}

class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {}

class RegisterFailure extends RegisterState {
  RegisterFailure(this.message);
  final String message;
}

class RegisterBloc extends Bloc<RegisterRequested, RegisterState> {
  RegisterBloc(AuthRepository repository) : super(RegisterInitial()) {
    on<RegisterRequested>((event, emit) async {
      emit(RegisterLoading());
      try {
        await repository.register(event.data);
        emit(RegisterSuccess());
      } on AuthException catch (e) {
        emit(RegisterFailure(e.message));
      } catch (_) {
        emit(RegisterFailure(connectionError));
      }
    });
  }
}
