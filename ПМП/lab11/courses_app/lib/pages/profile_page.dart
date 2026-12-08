import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/course_bloc.dart';
import '../bloc/presence_bloc.dart';
import 'notifications_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) return 'Нет данных';
    final local = date.toLocal();
    String pad(int value) => value.toString().padLeft(2, '0');
    return '${pad(local.day)}.${pad(local.month)}.${local.year} '
        '${pad(local.hour)}:${pad(local.minute)}:${pad(local.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2FC),
      appBar: AppBar(
        title: const Text('Мой профиль'),
        backgroundColor: const Color(0xFFF5F2FC),
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, auth) {
          final user = auth.user;
          if (user == null) {
            return const Center(child: Text('Войдите в аккаунт'));
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _CurrentUserCard(auth: auth),
              const SizedBox(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Уведомления'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsPage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ProfileField(
                label: 'Аккаунт создан',
                value: _formatDate(user.metadata.creationTime),
              ),
              _ProfileField(
                label: 'Последний вход',
                value: _formatDate(user.metadata.lastSignInTime),
              ),
              BlocBuilder<PresenceBloc, UserPresence>(
                builder: (context, presence) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileField(
                      label: 'Статус',
                      value: presence.loading
                          ? 'Загружается'
                          : presence.online
                          ? 'online'
                          : 'offline',
                    ),
                    _ProfileField(
                      label: 'Последняя активность',
                      value: _formatDate(presence.lastSeen),
                    ),
                    if (presence.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          presence.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (auth.error != null)
                Text(
                  auth.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CurrentUserCard extends StatelessWidget {
  const _CurrentUserCard({required this.auth});

  final AuthState auth;

  @override
  Widget build(BuildContext context) => ListTile(
    tileColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    leading: const Icon(Icons.account_circle_outlined),
    title: Text(auth.user?.email ?? 'Аккаунт', overflow: TextOverflow.ellipsis),
    subtitle: BlocBuilder<CourseBloc, CourseState>(
      builder: (context, catalog) => Text(
        catalog is CourseLoadSuccess
            ? '${catalog.currentUser.name} · ${catalog.currentUser.role}'
            : auth.user?.displayName ?? 'Загружается',
      ),
    ),
    trailing: IconButton(
      tooltip: 'Выйти',
      icon: const Icon(Icons.logout),
      onPressed: auth.busy
          ? null
          : () => context.read<AuthBloc>().add(const SignOutRequested()),
    ),
  );
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 4),
          SelectableText(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    ),
  );
}
