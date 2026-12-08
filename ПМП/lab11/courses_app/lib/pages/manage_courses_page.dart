import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';
import 'course_editor_page.dart';

class ManageCoursesPage extends StatelessWidget {
  const ManageCoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<CourseBloc, CourseState>(
      listenWhen: (previous, current) {
        if (current is! CourseLoadSuccess) return false;
        if (previous is CourseLoadSuccess &&
            previous.effect == current.effect) {
          return false;
        }
        return current.effect is CourseDeletedEffect;
      },
      listener: (context, state) {
        final effect =
            (state as CourseLoadSuccess).effect as CourseDeletedEffect;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Удаление «${effect.title}» запрошено')),
          );
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F6FF),
        appBar: AppBar(
          title: const Text('Manage courses'),
          backgroundColor: const Color(0xFFF7F6FF),
        ),
        body: BlocBuilder<CourseBloc, CourseState>(
          builder: (context, state) {
            if (state is! CourseLoadSuccess) {
              return const Center(child: Text('Catalog unavailable'));
            }
            if (!state.isAdmin) {
              return const Center(
                child: Text('Only admins can manage courses'),
              );
            }
            final courses = state.courses;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: courses.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    children: [
                      _AdminPanelSummary(state: state),
                      const SizedBox(height: 16),
                      if (courses.isEmpty) const Text('No courses yet'),
                    ],
                  );
                }
                final course = courses[index - 1];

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
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CourseEditorPage(course: course),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          color: Colors.red,
                          icon: const Icon(Icons.delete_outline),
                          onPressed:
                              !state.adminConfig.deleteEnabled ||
                                  state.operation == CourseOperation.deleting
                              ? null
                              : () => context.read<CourseBloc>().add(
                                  CourseDeleteRequested(course.id),
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF7845F9),
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
          onPressed: () {
            final state = context.read<CourseBloc>().state;
            if (state is! CourseLoadSuccess || !state.isAdmin) return;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CourseEditorPage()),
            );
          },
        ),
      ),
    );
  }
}

class _AdminPanelSummary extends StatelessWidget {
  const _AdminPanelSummary({required this.state});
  final CourseLoadSuccess state;

  @override
  Widget build(BuildContext context) {
    final background = Color(state.adminConfig.panelColor);
    final foreground =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Панель администратора',
            style: TextStyle(
              color: foreground,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Курсов: ${state.courses.length}',
            style: TextStyle(color: foreground),
          ),
          const SizedBox(height: 8),
          Text(
            state.adminConfig.deleteEnabled
                ? 'Удаление курсов включено'
                : 'Удаление курсов временно отключено',
            style: TextStyle(color: foreground),
          ),
        ],
      ),
    );
  }
}
