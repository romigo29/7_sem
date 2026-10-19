import 'package:flutter/material.dart';

class CourseDetailsPage extends StatelessWidget {
  const CourseDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      appBar: CourseDetailsHeader(),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoursePreview(),

            SizedBox(height: 22),

            CoursePrice(),

            SizedBox(height: 16),

            CourseInfoSection(),

            SizedBox(height: 24),

            CourseDescription(),

            SizedBox(height: 20),

            CourseLearningFormat(),
          ],
        ),
      ),

      bottomNavigationBar: const CourseEnrollmentBar(),
    );
  }
}

class CourseDetailsHeader extends AppBar {
  CourseDetailsHeader({super.key})
    : super(
        backgroundColor: const Color(0xFFF7F6FF),
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 64,

        title: const Text(
          'Course Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),

        centerTitle: true,
        leadingWidth: 64,

        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: DetailsHeaderButton(icon: Icons.chevron_left_rounded),
          ),
        ),

        actions: [
          DetailsHeaderButton(icon: Icons.shopping_bag_outlined),

          const SizedBox(width: 8),

          DetailsHeaderButton(icon: Icons.bookmark_border_rounded),

          const SizedBox(width: 16),
        ],
      );
}

class CoursePreview extends StatelessWidget {
  const CoursePreview({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),

      child: SizedBox(
        height: 220,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/design_beginner.jpg', fit: BoxFit.cover),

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

                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.amber, size: 16),

                    SizedBox(width: 4),

                    Text(
                      '4.8',
                      style: TextStyle(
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
    );
  }
}

class CoursePrice extends StatelessWidget {
  const CoursePrice({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Design for Beginner',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              '\$49.99',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202124),
              ),
            ),

            const SizedBox(width: 3),

            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                'with 50% off',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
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
  const CourseDescription({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About the Course',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),

        SizedBox(height: 10),

        Text(
          'This beginner-friendly course is designed to introduce '
          'you to the fundamentals of UI/UX design, helping you '
          'build beautiful, user-friendly digital experiences. '
          'Whether you are a complete beginner, a graphic designer '
          'transitioning to UI/UX, or a developer looking to',

          style: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF666670)),
        ),

        SizedBox(height: 4),

        Text(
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
  const CourseEnrollmentBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(

      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        color: Colors.white,

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Courses Fee',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),

                Text(
                  '\$49.99',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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

  const DetailsHeaderButton({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),

      child: InkWell(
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
