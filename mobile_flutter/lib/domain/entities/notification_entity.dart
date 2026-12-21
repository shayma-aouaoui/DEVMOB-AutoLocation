import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  const NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.channel,
    required this.read,
    required this.createdAt,
    this.bookingId,
  });

  final String id;
  final String title;
  final String message;
  final String channel;
  final bool read;
  final DateTime createdAt;
  final String? bookingId;

  NotificationEntity copyWith({bool? read}) {
    return NotificationEntity(
      id: id,
      title: title,
      message: message,
      channel: channel,
      read: read ?? this.read,
      createdAt: createdAt,
      bookingId: bookingId,
    );
  }

  @override
  List<Object?> get props => [id, title, message, channel, read, createdAt, bookingId];
}
