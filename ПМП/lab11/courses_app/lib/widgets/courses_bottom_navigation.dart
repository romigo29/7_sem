import 'package:flutter/material.dart';

import '../pages/profile_page.dart';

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
                      ProfileNavButton(),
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

class ProfileNavButton extends StatelessWidget {
  const ProfileNavButton({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF8F8F8),
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(
      width: 52,
      height: 58,
      child: IconButton(
        tooltip: 'Мой профиль',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const ProfilePage())),
        icon: const Icon(Icons.person_rounded, color: Colors.black, size: 25),
      ),
    ),
  );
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
          Flexible(
            child: Text(
              'Courses',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
