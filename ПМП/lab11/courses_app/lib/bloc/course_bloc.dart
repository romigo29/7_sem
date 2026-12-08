import 'dart:async';

import 'package:bloc/bloc.dart';

import '../models/admin_panel_config.dart';
import '../repositories/course_repository.dart';
import 'course_effect.dart';
import 'course_event.dart';
import 'course_state.dart';
import 'remote_config_bloc.dart';

export 'course_effect.dart';
export 'course_event.dart';
export 'course_state.dart';

class CourseBloc extends Bloc<CourseEvent, CourseState> {
  CourseBloc({required this._repository, RemoteConfigBloc? remoteConfigBloc})
    : _adminConfig = remoteConfigBloc?.state.config ?? const AdminPanelConfig(),
      super(const CourseInitial()) {
    on<CourseAdminConfigChanged>((event, emit) {
      _adminConfig = event.config;
      final current = state;
      if (current is CourseLoadSuccess) {
        emit(current.copyWith(adminConfig: event.config));
      }
    });
    on<CourseLoadRequested>(_onLoadRequested);
    on<CourseFavoriteToggled>(_onFavoriteToggled);
    on<CourseSaveRequested>(_onSaveRequested);
    on<CourseDeleteRequested>(_onDeleteRequested);
    on<CourseSnapshotReceived>(_onSnapshotReceived);
    on<CourseWatchFailed>(_onWatchFailed);
    _configSubscription = remoteConfigBloc?.stream
        .map((state) => state.config)
        .distinct()
        .listen((config) => add(CourseAdminConfigChanged(config)));
  }

  final CourseRepository _repository;
  AdminPanelConfig _adminConfig;
  StreamSubscription<AdminPanelConfig>? _configSubscription;

  StreamSubscription<CourseSnapshot>? _subscription;
  int _generation = 0;

  Future<void> _onLoadRequested(
    CourseLoadRequested event,
    Emitter<CourseState> emit,
  ) async {
    final current = state;
    if (current is CourseLoadInProgress) return;
    if (current is CourseLoadSuccess && current.isBusy) return;
    final generation = ++_generation;
    emit(const CourseLoadInProgress());
    await _subscription?.cancel();
    if (emit.isDone) return;
    _subscription = _repository.watch().listen(
      (snapshot) => add(CourseSnapshotReceived(snapshot, generation)),
      onError: (Object error) => add(CourseWatchFailed(error, generation)),
    );
  }

  void _onSnapshotReceived(
    CourseSnapshotReceived event,
    Emitter<CourseState> emit,
  ) {
    if (event.generation != _generation) return;
    final current = state;
    emit(
      current is CourseLoadSuccess
          ? current.copyWith(snapshot: event.snapshot)
          : CourseLoadSuccess(
              snapshot: event.snapshot,
              adminConfig: _adminConfig,
            ),
    );
  }

  void _onWatchFailed(CourseWatchFailed event, Emitter<CourseState> emit) {
    if (event.generation != _generation) return;
    final current = state;
    if (current is CourseLoadSuccess) {
      emit(_failed(current, event.error));
    } else {
      emit(CourseLoadFailure(_message(event.error)));
    }
  }

  Future<void> _onFavoriteToggled(
    CourseFavoriteToggled event,
    Emitter<CourseState> emit,
  ) async {
    final current = state;
    if (current is! CourseLoadSuccess || current.isBusy) return;
    emit(
      current.copyWith(
        operation: CourseOperation.togglingFavorite,
        clearEffect: true,
      ),
    );
    try {
      await _repository.toggleFavorite(
        event.courseId,
        remove: current.isFavorite(event.courseId),
      );
      _finish(emit);
    } catch (error) {
      _finish(emit, effect: CourseFailureEffect(_message(error)));
    }
  }

  Future<void> _onSaveRequested(
    CourseSaveRequested event,
    Emitter<CourseState> emit,
  ) async {
    final current = state;
    if (current is! CourseLoadSuccess || current.isBusy) return;
    if (!current.isAdmin) {
      emit(_failed(current, StateError('Only admins can manage courses')));
      return;
    }
    emit(
      current.copyWith(operation: CourseOperation.saving, clearEffect: true),
    );
    try {
      await _repository.saveCourse(
        event.course,
        isNew: current.courseById(event.course.id) == null,
      );
      _finish(emit, effect: const CourseSavedEffect());
    } catch (error) {
      _finish(emit, effect: CourseFailureEffect(_message(error)));
    }
  }

  Future<void> _onDeleteRequested(
    CourseDeleteRequested event,
    Emitter<CourseState> emit,
  ) async {
    final current = state;
    if (current is! CourseLoadSuccess || current.isBusy) return;
    if (!current.isAdmin) {
      emit(_failed(current, StateError('Only admins can manage courses')));
      return;
    }
    if (!current.adminConfig.deleteEnabled) {
      emit(_failed(current, StateError('Удаление курсов временно отключено')));
      return;
    }
    final title = current.courseById(event.courseId)?.title ?? 'Course';
    emit(
      current.copyWith(operation: CourseOperation.deleting, clearEffect: true),
    );
    try {
      await _repository.deleteCourse(event.courseId);
      _finish(emit, effect: CourseDeletedEffect(title));
    } catch (error) {
      _finish(emit, effect: CourseFailureEffect(_message(error)));
    }
  }

  void _finish(Emitter<CourseState> emit, {CourseEffect? effect}) {
    final current = state as CourseLoadSuccess;
    emit(current.copyWith(operation: CourseOperation.idle, effect: effect));
  }

  CourseLoadSuccess _failed(CourseLoadSuccess previous, Object error) {
    return previous.copyWith(
      operation: CourseOperation.idle,
      effect: CourseFailureEffect(_message(error)),
    );
  }

  @override
  Future<void> close() async {
    await _configSubscription?.cancel();
    await _subscription?.cancel();
    await super.close();
  }

  static String _message(Object error) => error
      .toString()
      .replaceFirst('Bad state: ', '')
      .replaceFirst('Invalid argument(s): ', '');
}
