import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/course_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/remote_config_bloc.dart';
import 'pages/auth_page.dart';
import 'pages/courses_page.dart';
import 'pages/profile_page.dart';
import 'repositories/course_repository.dart';
import 'services/analytics_service.dart';

class AuthenticationApp extends StatelessWidget {
  const AuthenticationApp({
    super.key,
    this.courseRepository,
    this.remoteConfigBloc,
    this.analytics,
  });

  final CourseRepository? courseRepository;
  final RemoteConfigBloc? remoteConfigBloc;
  final AnalyticsService? analytics;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (!state.initialized) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }
        final user = state.user;
        if (user == null) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
            home: const AuthPage(),
          );
        }

        return BlocProvider(
          key: ValueKey(user.uid),
          create: (_) => CourseBloc(
            remoteConfigBloc: remoteConfigBloc,
            repository:
                courseRepository ??
                CourseRepository(
                  userUid: user.uid,
                  userEmail: user.email,
                  analytics: analytics,
                ),
          )..add(const CourseLoadRequested()),
          child: const CoursesApp(),
        );
      },
    );
  }
}

class CoursesApp extends StatelessWidget {
  const CoursesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      home: BlocConsumer<CourseBloc, CourseState>(
        listenWhen: (previous, current) =>
            current is CourseLoadSuccess &&
            current.effect is CourseFailureEffect &&
            (previous is! CourseLoadSuccess ||
                previous.effect != current.effect),
        listener: (context, state) {
          final effect =
              (state as CourseLoadSuccess).effect as CourseFailureEffect;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(effect.message)));
        },
        builder: (context, state) {
          return switch (state) {
            CourseInitial() || CourseLoadInProgress() => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            CourseLoadFailure(:final message) => Scaffold(
              appBar: AppBar(
                title: const Text('Courses'),
                actions: [
                  IconButton(
                    tooltip: 'Мой профиль',
                    icon: const Icon(Icons.person_rounded),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfilePage(),
                      ),
                    ),
                  ),
                ],
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => context.read<CourseBloc>().add(
                          const CourseLoadRequested(),
                        ),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            CourseLoadSuccess() => const CoursesPage(),
          };
        },
      ),
    );
  }
}
