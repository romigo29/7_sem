import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class PushMessage extends Equatable {
  const PushMessage({required this.title, required this.body, this.id});

  factory PushMessage.fromRemote(RemoteMessage message) => PushMessage(
    id: message.messageId,
    title: message.notification?.title ?? 'CourseApp',
    body: message.notification?.body ?? '',
  );

  final String? id;
  final String title;
  final String body;

  @override
  List<Object?> get props => [id, title, body];
}
