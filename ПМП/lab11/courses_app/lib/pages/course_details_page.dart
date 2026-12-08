import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';

class CourseDetailsPage extends StatelessWidget {
  final int courseId;

  const CourseDetailsPage({super.key, required this.courseId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseBloc, CourseState>(
      builder: (context, state) {
        final course = state is CourseLoadSuccess
            ? state.courseById(courseId)
            : null;

        if (course == null) {
          return const Scaffold(body: Center(child: Text('Course not found')));
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF7F6FF),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF7F6FF),
            surfaceTintColor: Colors.transparent,
            centerTitle: true,
            title: const Text(
              'Course Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            actions: [
              const Icon(Icons.shopping_bag_outlined),
              const SizedBox(width: 8),
              _FavoriteButton(courseId: courseId),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(course.imagePath, fit: BoxFit.cover),
                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${course.rating} '
                                  '(${course.reviews} reviews)',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  course.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      course.formattedPrice,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (course.discount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        'with ${course.discount}% off',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CourseInfoChip(
                      icon: Icons.circle,
                      text: course.start,
                      iconSize: 10,
                    ),
                    CourseInfoChip(
                      icon: Icons.calendar_month_rounded,
                      text: '${course.daysLeft} Days Left',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CourseInfoChip(
                      icon: Icons.people_rounded,
                      text: '${course.places} Left',
                    ),
                    CourseInfoChip(
                      icon: Icons.wifi_tethering_rounded,
                      text: '${course.lessons} Classes',
                    ),
                    CourseInfoChip(
                      icon: Icons.description_rounded,
                      text: '${course.projects} Projects',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'About the Course',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  course.description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF666670),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.language_rounded, size: 17),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.format,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            course.pace,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Courses Fee'),
                      Text(
                        course.formattedPrice,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7845F9),
                        foregroundColor: Colors.yellow,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Enroll Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseBloc, CourseState>(
      buildWhen: (previous, current) {
        final wasFavorite =
            previous is CourseLoadSuccess && previous.isFavorite(courseId);
        final isFavorite =
            current is CourseLoadSuccess && current.isFavorite(courseId);
        return wasFavorite != isFavorite;
      },
      builder: (context, state) {
        final favorite =
            state is CourseLoadSuccess && state.isFavorite(courseId);
        return IconButton(
          onPressed: () =>
              context.read<CourseBloc>().add(CourseFavoriteToggled(courseId)),
          tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            favorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: favorite ? const Color(0xFF7845F9) : Colors.black,
          ),
        );
      },
    );
  }
}

class CourseInfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final double iconSize;

  const CourseInfoChip({
    super.key,
    required this.icon,
    required this.text,
    this.iconSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
