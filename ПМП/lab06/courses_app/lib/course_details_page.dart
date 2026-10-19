import 'package:flutter/material.dart';

import 'course.dart';

class CourseDetailsPage extends StatelessWidget {
  final Course course;

  const CourseDetailsPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      appBar: CourseDetailsHeader(
        onBack: () {
          Navigator.pop(context);
        },
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoursePreview(course: course),

            const SizedBox(height: 22),

            CoursePrice(course: course),

            const SizedBox(height: 16),

            const CourseInfoSection(),

            const SizedBox(height: 24),

            CourseDescription(description: course.description),

            const SizedBox(height: 24),

            const CourseLearningFormat(),
          ],
        ),
      ),

      bottomNavigationBar: CourseEnrollmentBar(course: course),
    );
  }
}

class CourseDetailsHeader extends AppBar {
  CourseDetailsHeader({super.key, required VoidCallback onBack})
    : super(
        backgroundColor: const Color(0xFFF7F6FF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 64,
        centerTitle: true,

        title: const Text(
          'Course Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),

        leadingWidth: 64,

        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: DetailsHeaderButton(
              icon: Icons.chevron_left_rounded,
              onPressed: onBack,
            ),
          ),
        ),

        actions: const [
          DetailsHeaderButton(icon: Icons.shopping_bag_outlined),

          SizedBox(width: 8),

          DetailsHeaderButton(icon: Icons.bookmark_border_rounded),

          SizedBox(width: 16),
        ],
      );
}

class CoursePreview extends StatefulWidget {
  final Course course;

  const CoursePreview({super.key, required this.course});

  @override
  State<CoursePreview> createState() => _CoursePreviewState();
}

class _CoursePreviewState extends State<CoursePreview> {
  final PageController _controller = PageController();

  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.course.images;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),

          child: AspectRatio(
            aspectRatio: 16 / 9,

            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _controller,
                  itemCount: images.length,

                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },

                  itemBuilder: (context, index) {
                    return Image.asset(images[index], fit: BoxFit.cover);
                  },
                ),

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

                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                        width: 0.7,
                      ),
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
                          widget.course.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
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

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _currentPage == 0
                  ? null
                  : () {
                      _controller.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                      );
                    },

              icon: const Icon(Icons.chevron_left_rounded),
            ),

            Text('${_currentPage + 1} / ${images.length}'),

            IconButton(
              onPressed: _currentPage == images.length - 1
                  ? null
                  : () {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                      );
                    },

              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class CoursePrice extends StatelessWidget {
  final Course course;

  const CoursePrice({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              course.formattedPrice,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202124),
              ),
            ),

            if (course.discountPercent > 0) ...[
              const SizedBox(width: 3),

              Padding(
                padding: const EdgeInsets.only(bottom: 2),

                child: Text(
                  'with ${course.discountPercent}% off',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class CourseInfoSection extends StatelessWidget {
  const CourseInfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CourseInfoChip(
              icon: Icons.circle,
              text: 'Feb 10, 5:00 PM',
              iconSize: 10,
            ),

            CourseInfoChip(
              icon: Icons.calendar_month_rounded,
              text: '16 Day Left',
            ),
          ],
        ),

        SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            CourseInfoChip(icon: Icons.people_rounded, text: '59 Left'),

            CourseInfoChip(
              icon: Icons.wifi_tethering_rounded,
              text: '48 Class',
            ),

            CourseInfoChip(
              icon: Icons.description_rounded,
              text: '12 Projects',
            ),
          ],
        ),
      ],
    );
  }
}

class CourseDescription extends StatelessWidget {
  final String description;

  const CourseDescription({super.key, required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'About the Course',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),

        const SizedBox(height: 10),

        Text(
          description,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            height: 1.4,
            color: Color(0xFF666670),
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          'Show More...',
          style: TextStyle(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class CourseLearningFormat extends StatelessWidget {
  const CourseLearningFormat({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.language_rounded, size: 17, color: Colors.black),

        SizedBox(width: 10),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '100% Online',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),

            SizedBox(height: 5),

            Text(
              'Self-paced learning',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}

class CourseEnrollmentBar extends StatelessWidget {
  final Course course;

  const CourseEnrollmentBar({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,

      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        color: Colors.white,

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Courses Fee',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),

                Text(
                  course.formattedPrice,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 60,

              child: FilledButton(
                onPressed: () {
                  Navigator.pop<Course>(context, course);
                },

                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7845F9),
                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                child: const Text(
                  'Enroll Now',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailsHeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const DetailsHeaderButton({super.key, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),

      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),

        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, color: Colors.black, size: 22),
        ),
      ),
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
          Icon(icon, size: iconSize, color: Colors.black),

          const SizedBox(width: 8),

          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
