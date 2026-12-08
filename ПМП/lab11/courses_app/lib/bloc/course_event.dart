import '../models/catalog_models.dart';
import '../models/admin_panel_config.dart';
import '../repositories/course_repository.dart';

sealed class CourseEvent {
  const CourseEvent();
}

final class CourseLoadRequested extends CourseEvent {
  const CourseLoadRequested();
}

final class CourseAdminConfigChanged extends CourseEvent {
  const CourseAdminConfigChanged(this.config);
  final AdminPanelConfig config;
}

final class CourseSnapshotReceived extends CourseEvent {
  const CourseSnapshotReceived(this.snapshot, this.generation);
  final CourseSnapshot snapshot;
  final int generation;
}

final class CourseWatchFailed extends CourseEvent {
  const CourseWatchFailed(this.error, this.generation);
  final Object error;
  final int generation;
}

final class CourseFavoriteToggled extends CourseEvent {
  const CourseFavoriteToggled(this.courseId);

  final int courseId;
}

final class CourseSaveRequested extends CourseEvent {
  const CourseSaveRequested(this.course);

  final Course course;
}

final class CourseDeleteRequested extends CourseEvent {
  const CourseDeleteRequested(this.courseId);

  final int courseId;
}
