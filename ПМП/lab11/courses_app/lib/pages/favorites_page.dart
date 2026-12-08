import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';
import 'course_details_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: const Color(0xFFF7F6FF),
      ),
      body: BlocBuilder<CourseBloc, CourseState>(
        builder: (context, state) {
          if (state is! CourseLoadSuccess) {
            return const Center(child: Text('Catalog unavailable'));
          }
          final courses = state.favoriteCourses;

          if (courses.isEmpty) {
            return const Center(child: Text('No favorite courses yet'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];

              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      course.imagePath,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(course.title),
                  subtitle: Text(course.formattedPrice),
                  trailing: IconButton(
                    tooltip: 'Remove from favorites',
                    icon: const Icon(
                      Icons.bookmark_rounded,
                      color: Color(0xFF7845F9),
                    ),
                    onPressed: () => context.read<CourseBloc>().add(
                      CourseFavoriteToggled(course.id),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CourseDetailsPage(courseId: course.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
