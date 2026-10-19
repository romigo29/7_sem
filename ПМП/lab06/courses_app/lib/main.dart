import 'dart:ui';

import 'package:flutter/material.dart';

import 'camera_page.dart';
import 'course.dart';
import 'course_details_page.dart';
import 'platform_channels_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CameraPhotoStore.restoreLostPhoto();
  runApp(const CoursesApp());
}

class CoursesApp extends StatelessWidget {
  const CoursesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),

      home: const CoursesPage(),
      onGenerateRoute: (settings) {
        if (settings.name == '/course') {
          final course = settings.arguments;

          if (course is! Course) {
            throw ArgumentError(
              'Для маршрута /course необходимо передать объект Course',
            );
          }

          return MaterialPageRoute<Course>(
            settings: settings,
            builder: (context) {
              return CourseDetailsPage(course: course);
            },
          );
        }

        throw FlutterError('Неизвестный маршрут: ${settings.name}');
      },
    );
  }
}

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

        actions: [
          IconButton(
            tooltip: 'Platform Channels',
            icon: const Icon(Icons.battery_charging_full),

            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (context) {
                    return const PlatformChannelsPage();
                  },
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Фото с камеры',
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const CameraPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 18, 16, 140),
              children: [
                SizedBox(height: 12),

                SearchBarWidget(),

                SizedBox(height: 26),

                Text(
                  'What do you want to learn?',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),

                SizedBox(height: 12),

                CourseCategories(),

                SizedBox(height: 28),

                SectionHeader(title: 'Popular Right Now'),

                SizedBox(height: 6),

                PopularCourses(),

                SizedBox(height: 28),

                SectionHeader(title: 'Hot Deals & Discounts'),

                SizedBox(height: 6),

                DiscountCourses(),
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

class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),

          const Icon(Icons.search_rounded, size: 28, color: Colors.black),

          const SizedBox(width: 10),

          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),

          Container(width: 1, height: 28, color: const Color(0xFFE5E5E5)),

          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded, color: Colors.black, size: 26),
          ),

          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class CourseCategories extends StatelessWidget {
  const CourseCategories({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          CategoryButton(
            icon: Icons.grid_view_rounded,
            text: '',
            selected: true,
          ),

          SizedBox(width: 8),

          CategoryButton(icon: Icons.draw_rounded, text: 'Graphic Design'),

          SizedBox(width: 8),

          CategoryButton(
            icon: Icons.design_services_outlined,
            text: 'Visual Design',
          ),
        ],
      ),
    );
  }
}

class PopularCourses extends StatelessWidget {
  const PopularCourses({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          CourseCard(course: graphicCourse, width: 230, height: 190),

          SizedBox(width: 10),

          CourseCard(course: creativeCourse, width: 230, height: 190),
        ],
      ),
    );
  }
}

class DiscountCourses extends StatelessWidget {
  const DiscountCourses({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          CourseCard(course: beginnerCourse, width: 250, height: 180),

          SizedBox(width: 10),

          CourseCard(
            course: workspaceCourse,
            useNamedRoute: true,
            width: 230,
            height: 180,
          ),
        ],
      ),
    );
  }
}

class CoursesBottomNavigation extends StatelessWidget {
  const CoursesBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Container(
        color: const Color(0xFFF5F2FC).withValues(alpha: 1),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NavButton(icon: Icons.home_rounded),
                      SizedBox(width: 4),
                      CoursesNavButton(),
                      SizedBox(width: 4),
                      NavButton(icon: Icons.card_giftcard_rounded),
                      SizedBox(width: 4),
                      NavButton(icon: Icons.videocam_rounded),
                      SizedBox(width: 4),
                      NavButton(icon: Icons.person_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool selected;

  const CategoryButton({
    super.key,
    required this.icon,
    required this.text,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: selected ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 21, color: selected ? Colors.white : Colors.black),

          if (text.isNotEmpty) ...[
            const SizedBox(width: 7),

            Text(
              text,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
        ),

        TextButton(
          onPressed: () {},
          child: const Text(
            'Show more',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class CourseCard extends StatelessWidget {
  final Course course;
  final bool useNamedRoute;

  final double width;
  final double height;
  final bool blurTitleBackground;
  final double priceBackgroundOpacity;

  String get imagePath => course.imagePath;

  String get title => course.title;

  String get price => course.formattedPrice;

  const CourseCard({
    super.key,
    required this.course,
    this.useNamedRoute = false,
    this.width = 230,
    this.height = 185,
    this.blurTitleBackground = true,
    this.priceBackgroundOpacity = 0.55,
  });

  Future<void> _openCourse(BuildContext context) async {
    final Course? selectedCourse;

    if (useNamedRoute) {
      selectedCourse = await Navigator.pushNamed<Course>(
        context,
        '/course',
        arguments: course,
      );
    } else {
      selectedCourse = await Navigator.push<Course>(
        context,
        MaterialPageRoute<Course>(
          builder: (context) {
            return CourseDetailsPage(course: course);
          },
        ),
      );
    }

    if (!context.mounted || selectedCourse == null) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Выбран курс: ${selectedCourse.title}, '
            '${selectedCourse.formattedPrice}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openCourse(context),
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imagePath, fit: BoxFit.cover),
              ShaderMask(
                shaderCallback: (bounds) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.55, 0.75, 0.9],
                    colors: [
                      Colors.transparent,
                      Color(0x80FFFFFF),
                      Colors.white,
                    ],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Image.asset(imagePath, fit: BoxFit.cover),
                ),
              ),

              Positioned(
                left: 14,
                right: 10,
                bottom: 13,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: priceBackgroundOpacity,
                    ),

                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    price,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavButton extends StatelessWidget {
  final IconData icon;

  const NavButton({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, size: 25, color: Colors.black),
    );
  }
}

class CoursesNavButton extends StatelessWidget {
  const CoursesNavButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 58,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_center_rounded, color: Colors.white, size: 21),

          SizedBox(width: 8),

          Text(
            'Courses',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
