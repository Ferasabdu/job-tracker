import 'package:flutter_bloc/flutter_bloc.dart';

import 'applications_repository.dart';
import 'job_application.dart';

// Events
sealed class ApplicationsEvent {}

class LoadApplications extends ApplicationsEvent {}

class AddApplication extends ApplicationsEvent {
  AddApplication(this.data);
  final Map<String, dynamic> data;
}

class EditApplication extends ApplicationsEvent {
  EditApplication(this.id, this.data);
  final int id;
  final Map<String, dynamic> data;
}

class UpdateStatus extends ApplicationsEvent {
  UpdateStatus(this.item, this.status);
  final JobApplication item;
  final JobStatus status;
}

class DeleteApplication extends ApplicationsEvent {
  DeleteApplication(this.id);
  final int id;
}

class ChangeFilter extends ApplicationsEvent {
  ChangeFilter(this.status);
  final JobStatus? status; // null means all
}

class SearchChanged extends ApplicationsEvent {
  SearchChanged(this.query);
  final String query;
}

// State
class ApplicationsState {
  const ApplicationsState({
    this.items = const [],
    this.filter,
    this.query = '',
    this.loaded = false,
    this.busy = false,
    this.failed = false,
    this.message,
    this.isError = false,
    this.sessionExpired = false,
  });

  final List<JobApplication> items;
  final JobStatus? filter;
  final String query;
  final bool loaded, busy, failed, isError, sessionExpired;
  final String? message; // shown once, then cleared

  int count(JobStatus? status) => status == null
      ? items.length
      : items.where((a) => a.status == status).length;

  List<JobApplication> get visible {
    final q = query.trim().toLowerCase();
    return [
      for (final a in items)
        if ((filter == null || a.status == filter) &&
            '${a.company} ${a.position}'.toLowerCase().contains(q))
          a,
    ];
  }

  ApplicationsState copyWith({
    List<JobApplication>? items,
    JobStatus? Function()? filter,
    String? query,
    bool? loaded,
    bool? busy,
    bool? failed,
    String? message,
    bool isError = false,
    bool sessionExpired = false,
  }) {
    return ApplicationsState(
      items: items ?? this.items,
      filter: filter != null ? filter() : this.filter,
      query: query ?? this.query,
      loaded: loaded ?? this.loaded,
      busy: busy ?? this.busy,
      failed: failed ?? this.failed,
      message: message,
      isError: isError,
      sessionExpired: sessionExpired,
    );
  }
}

// Bloc
class ApplicationsBloc extends Bloc<ApplicationsEvent, ApplicationsState> {
  ApplicationsBloc(this.repository) : super(const ApplicationsState()) {
    on<LoadApplications>((event, emit) async {
      emit(state.copyWith(busy: true, failed: false));
      try {
        final items = await repository.fetch();
        emit(state.copyWith(items: items, loaded: true, busy: false));
      } on SessionExpired {
        emit(state.copyWith(busy: false, sessionExpired: true));
      } catch (_) {
        emit(state.copyWith(busy: false, failed: true));
      }
    });

    on<AddApplication>(
      (event, emit) =>
          _run(emit, () => repository.create(event.data), 'Application added'),
    );

    on<EditApplication>(
      (event, emit) => _run(
        emit,
        () => repository.update(event.id, event.data),
        'Changes saved',
      ),
    );

    on<UpdateStatus>(
      (event, emit) => _run(
        emit,
        () => repository.update(event.item.id, {
          // The backend always requires company and position
          'company': event.item.company,
          'position': event.item.position,
          'status': event.status.name,
        }),
        'Status changed to ${event.status.label}',
      ),
    );

    on<DeleteApplication>(
      (event, emit) =>
          _run(emit, () => repository.delete(event.id), 'Application deleted'),
    );

    on<ChangeFilter>(
      (event, emit) => emit(state.copyWith(filter: () => event.status)),
    );

    on<SearchChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
  }

  final ApplicationsRepository repository;

  /// Runs a change, then reloads the list. The old list stays visible.
  Future<void> _run(
    Emitter<ApplicationsState> emit,
    Future<void> Function() action,
    String success,
  ) async {
    emit(state.copyWith(busy: true));
    try {
      await action();
      final items = await repository.fetch();
      emit(
        state.copyWith(
          items: items,
          loaded: true,
          busy: false,
          failed: false,
          message: success,
        ),
      );
    } on SessionExpired {
      emit(state.copyWith(busy: false, sessionExpired: true));
    } catch (_) {
      emit(
        state.copyWith(
          busy: false,
          message: 'That did not work. Please try again.',
          isError: true,
        ),
      );
    }
  }
}
