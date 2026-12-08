import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';
import '../pages/favorites_page.dart';
import '../pages/manage_courses_page.dart';

class CourseActions extends StatelessWidget {
  const CourseActions({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseBloc, CourseState>(
      buildWhen: (previous, current) =>
          previous is! CourseLoadSuccess ||
          current is! CourseLoadSuccess ||
          previous.isAdmin != current.isAdmin,
      builder: (context, state) {
        final isAdmin = state is CourseLoadSuccess && state.isAdmin;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Favorites',
              icon: const Icon(Icons.bookmarks_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoritesPage(),
                  ),
                );
              },
            ),
            if (isAdmin)
              IconButton(
                tooltip: 'Manage courses',
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManageCoursesPage(),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
