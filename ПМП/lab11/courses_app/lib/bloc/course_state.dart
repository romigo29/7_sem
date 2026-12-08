import 'dart:math';

import 'package:equatable/equatable.dart';

import '../models/catalog_models.dart';
import '../models/admin_panel_config.dart';
import '../repositories/course_repository.dart';
import 'course_effect.dart';

sealed class CourseState extends Equatable {
  const CourseState();

  @override
  List<Object?> get props => const [];
}

final class CourseInitial extends CourseState {
  const CourseInitial();
}

final class CourseLoadInProgress extends CourseState {
  const CourseLoadInProgress();
}

final class CourseLoadFailure extends CourseState {
  const CourseLoadFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CourseLoadSuccess extends CourseState {
  const CourseLoadSuccess({
    required this.snapshot,
    this.operation = CourseOperation.idle,
    this.effect,
    this.adminConfig = const AdminPanelConfig(),
  });

  final CourseSnapshot snapshot;
  final CourseOperation operation;
  final CourseEffect? effect;
  final AdminPanelConfig adminConfig;

  AppUser get currentUser => snapshot.currentUser;
  List<Course> get courses => snapshot.courses;

  bool get isAdmin => currentUser.role == 'admin';

  bool get isBusy => operation != CourseOperation.idle;

  int get nextCourseId {
    final random = Random.secure();
    return random.nextInt(1 << 26) * (1 << 26) + random.nextInt(1 << 26) + 1;
  }

  Course? courseById(int courseId) {
    for (final course in courses) {
      if (course.id == courseId) return course;
    }
    return null;
  }

  List<Course> coursesByDiscount({required bool discounted}) => courses
      .where((course) => (course.discount > 0) == discounted)
      .toList(growable: false);

  bool isFavorite(int courseId) =>
      snapshot.favoriteCourseIds.contains(courseId);

  List<Course> get favoriteCourses =>
      courses.where((course) => isFavorite(course.id)).toList(growable: false);

  CourseLoadSuccess copyWith({
    CourseSnapshot? snapshot,
    CourseOperation? operation,
    CourseEffect? effect,
    bool clearEffect = false,
    AdminPanelConfig? adminConfig,
  }) {
    return CourseLoadSuccess(
      snapshot: snapshot ?? this.snapshot,
      operation: operation ?? this.operation,
      effect: clearEffect ? null : effect ?? this.effect,
      adminConfig: adminConfig ?? this.adminConfig,
    );
  }

  @override
  List<Object?> get props => [snapshot, operation, effect, adminConfig];
}
