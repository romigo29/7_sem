import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/presence_bloc.dart';
import 'bloc/messaging_bloc.dart';
import 'bloc/remote_config_bloc.dart';
import 'repositories/auth_repository.dart';
import 'repositories/presence_repository.dart';
import 'repositories/messaging_repository.dart';
import 'repositories/remote_config_repository.dart';
import 'widgets/presence_lifecycle.dart';
import 'services/analytics_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final analytics = AnalyticsService();
  await analytics.initialize();
  final presence = PresenceRepository();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false,
          create: (_) => RemoteConfigBloc(repository: RemoteConfigRepository()),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => MessagingBloc(repository: MessagingRepository()),
        ),
        BlocProvider(
          create: (_) => AuthBloc(
            repository: AuthRepository(analytics: analytics),
            beforeSignOut: presence.stop,
          ),
        ),
        BlocProvider(
          create: (context) => PresenceBloc(
            authBloc: context.read<AuthBloc>(),
            repository: presence,
          ),
        ),
      ],
      child: PresenceLifecycle(
        child: Builder(
          builder: (context) => AuthenticationApp(
            analytics: analytics,
            remoteConfigBloc: context.read<RemoteConfigBloc>(),
          ),
        ),
      ),
    ),
  );
}
