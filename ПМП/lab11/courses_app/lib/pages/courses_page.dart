import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';
import '../widgets/catalog_controls.dart';
import '../widgets/course_actions.dart';
import '../widgets/courses_bottom_navigation.dart';
import '../widgets/courses_list.dart';
import 'course_editor_page.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F2FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Courses',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.black,
                  size: 30,
                ),
              ),
            ),
          ),
        ),
        actions: const [CourseActions()],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 140),
              children: [
                SearchBarWidget(),
                SizedBox(height: 26),
                Text(
                  'What do you want to learn?',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 12),
                CourseCategories(),
                SizedBox(height: 28),
                _CatalogSections(),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CoursesBottomNavigation(),
          ),
        ],
      ),
    );
  }
}

class _CatalogSections extends StatelessWidget {
  const _CatalogSections();

  @override
  Widget build(BuildContext context) => BlocBuilder<CourseBloc, CourseState>(
    builder: (context, state) {
      if (state is! CourseLoadSuccess) return const SizedBox.shrink();
      if (state.courses.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              const Icon(Icons.school_outlined, size: 48),
              const SizedBox(height: 12),
              const Text('No courses yet', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 8),
              const Text(
                'Courses will appear here when they are added.',
                textAlign: TextAlign.center,
              ),
              if (state.isAdmin) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add course'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CourseEditorPage(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: 'Popular Right Now'),
          SizedBox(height: 6),
          CoursesList(discounted: false),
          SizedBox(height: 28),
          SectionHeader(title: 'Hot Deals & Discounts'),
          SizedBox(height: 6),
          CoursesList(discounted: true),
        ],
      );
    },
  );
}
