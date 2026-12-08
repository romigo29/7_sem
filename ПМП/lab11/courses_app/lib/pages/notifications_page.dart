import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/messaging_bloc.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<MessagingBloc>().add(const MessagingRefreshed());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<MessagingBloc>().add(const MessagingRefreshed());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F2FC),
    appBar: AppBar(
      title: const Text('Уведомления'),
      backgroundColor: const Color(0xFFF5F2FC),
    ),
    body: BlocBuilder<MessagingBloc, MessagingState>(
      builder: (context, state) {
        if (!state.supported) {
          return const Center(
            child: Text('Push-уведомления настроены для Android.'),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                state.enabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
              title: Text(
                state.enabled
                    ? 'Уведомления включены'
                    : 'Уведомления выключены',
              ),
              subtitle: const Text('Новости и обновления курсов'),
            ),
            if (state.busy) const LinearProgressIndicator(),
            const SizedBox(height: 16),
            if (!state.enabled) ...[
              FilledButton(
                onPressed: state.busy
                    ? null
                    : () => context.read<MessagingBloc>().add(
                        const MessagingPermissionRequested(),
                      ),
                child: const Text('Разрешить уведомления'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Если запрос больше не появляется, включите уведомления CourseApp в настройках телефона.',
              ),
            ],
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  state.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Последнее сообщение',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (state.message case final message?)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(message.body),
                    ],
                  ),
                ),
              )
            else
              const Text(
                'Сообщений пока нет. Входящие уведомления появятся в шторке телефона.',
              ),
            const SizedBox(height: 24),
            Text('FID', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (state.installationId case final id?) ...[
              SelectableText(id),
              TextButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Скопировать'),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: id));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('FID скопирован')),
                    );
                  }
                },
              ),
            ] else
              const Text('FID ещё не получен'),
          ],
        );
      },
    ),
  );
}
