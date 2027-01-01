import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/applications/applications_repository.dart';

sealed class ApplicationsEvent {}

class LoadApplications extends ApplicationsEvent {}

class AddApplication extends ApplicationsEvent {
  final Map<String, String> data;
  AddApplication(this.data);
}

class DeleteApplication extends ApplicationsEvent {
  final int id;
  DeleteApplication(this.id);
}

class UpdateApplicationStatus extends ApplicationsEvent {
  final Map<String, dynamic> item;
  final String status;
  UpdateApplicationStatus(this.item, this.status);
}

class EditApplication extends ApplicationsEvent {
  final int id;
  final Map<String, String> data;
  EditApplication(this.id, this.data);
}

class ChangeFilter extends ApplicationsEvent {
  final String? status;
  ChangeFilter(this.status);
}

sealed class ApplicationsState {}

class ApplicationsLoading extends ApplicationsState {}

class ApplicationsLoaded extends ApplicationsState {
  final List<dynamic> items;
  ApplicationsLoaded(this.items);
}

class ApplicationsError extends ApplicationsState {}

class ApplicationsBloc extends Bloc<ApplicationsEvent, ApplicationsState> {
  String? filter;

  ApplicationsBloc(ApplicationsRepository repository)
    : super(ApplicationsLoading()) {
    on<ChangeFilter>((event, emit) async {
      filter = event.status;
      add(LoadApplications());
    });
    on<AddApplication>((event, emit) async {
      try {
        await repository.create(event.data);
        add(LoadApplications());
      } catch (_) {
        emit(ApplicationsError());
      }
    });
    on<LoadApplications>((event, emit) async {
      emit(ApplicationsLoading());
      try {
        final items = await repository.fetch(filter);
        emit(ApplicationsLoaded(items));
      } catch (_) {
        emit(ApplicationsError());
      }
    });
    on<DeleteApplication>((event, emit) async {
      try {
        await repository.delete(event.id);
        add(LoadApplications());
      } catch (_) {
        emit(ApplicationsError());
      }
    });
    on<UpdateApplicationStatus>((event, emit) async {
      try {
        await repository.updateStatus(event.item, event.status);
        add(LoadApplications());
      } catch (_) {
        emit(ApplicationsError());
      }
    });
    on<EditApplication>((event, emit) async {
      try {
        await repository.update(event.id, event.data);
        add(LoadApplications());
      } catch (_) {
        emit(ApplicationsError());
      }
    });
  }
}
