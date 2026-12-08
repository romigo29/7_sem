import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/course_bloc.dart';
import '../pages/course_details_page.dart';

class CoursesList extends StatelessWidget {
  final bool discounted;

  const CoursesList({super.key, required this.discounted});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseBloc, CourseState>(
      builder: (context, state) {
        if (state is! CourseLoadSuccess) return const SizedBox.shrink();
        final courses = state.coursesByDiscount(discounted: discounted);
        if (courses.isEmpty) {
          return SizedBox(
            height: 64,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                discounted
                    ? 'No discounted courses yet'
                    : 'No courses in this section yet',
              ),
            ),
          );
        }

        return SizedBox(
          height: discounted ? 180 : 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: courses.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final course = courses[index];
              final favorite = state.isFavorite(course.id);

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CourseDetailsPage(courseId: course.id),
                    ),
                  );
                },
                child: Stack(
                  children: [
                    CourseCard(
                      imagePath: course.imagePath,
                      title: course.title,
                      price: course.formattedPrice,
                      width: discounted && index == 0 ? 250 : 230,
                      height: discounted ? 180 : 190,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        child: IconButton(
                          tooltip: favorite
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                          padding: const EdgeInsets.all(6),
                          constraints: const BoxConstraints.tightFor(
                            width: 36,
                            height: 36,
                          ),
                          onPressed: state.isBusy
                              ? null
                              : () => context.read<CourseBloc>().add(
                                  CourseFavoriteToggled(course.id),
                                ),
                          icon: Icon(
                            favorite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: favorite
                                ? const Color(0xFF7845F9)
                                : Colors.black,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class CourseCard extends StatelessWidget {
  final String imagePath;
  final String title;
  final String? price;
  final double width;
  final double height;
  final double priceBackgroundOpacity;

  const CourseCard({
    super.key,
    required this.imagePath,
    required this.title,
    this.price,
    this.width = 230,
    this.height = 185,
    this.priceBackgroundOpacity = 0.55,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
                  colors: [Colors.transparent, Color(0x80FFFFFF), Colors.white],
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
            if (price != null)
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
                    price!,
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
    );
  }
}
