import 'package:flutter/material.dart';

void main() {
  runApp(const CoursesApp());
}

class CoursesApp extends StatelessWidget {
  const CoursesApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const CoursesPage(),
    );
  }
}

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  Widget navButton(IconData icon) {
    return Container(
      width: 52,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        icon,
        size: 25,
        color: Colors.black,
      ),
    );
  }

  Widget coursesButton() {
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
          Icon(
            Icons.business_center_rounded,
            color: Colors.white,
            size: 21,
          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Courses',
          style: TextStyle(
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
      ),
      body: const Center(
        child: Text('Содержимое страницы курсов'),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 82,
          color: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              navButton(Icons.home_rounded),
              coursesButton(),
              navButton(Icons.card_giftcard_rounded),
              navButton(Icons.videocam_rounded),
              navButton(Icons.person_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

