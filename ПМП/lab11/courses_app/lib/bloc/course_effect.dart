import 'package:equatable/equatable.dart';

enum CourseOperation { idle, togglingFavorite, saving, deleting }

sealed class CourseEffect extends Equatable {
  const CourseEffect();
}

final class CourseSavedEffect extends CourseEffect {
  const CourseSavedEffect();

  @override
  List<Object?> get props => const [];
}

final class CourseDeletedEffect extends CourseEffect {
  const CourseDeletedEffect(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

final class CourseFailureEffect extends CourseEffect {
  const CourseFailureEffect(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
