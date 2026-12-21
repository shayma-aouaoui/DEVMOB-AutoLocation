import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<List<NotificationEntity>> getMyNotifications();
  Future<NotificationEntity> markAsRead(NotificationEntity notification);
}
