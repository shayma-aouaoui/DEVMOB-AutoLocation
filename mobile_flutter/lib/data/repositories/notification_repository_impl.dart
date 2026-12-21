import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  final List<NotificationEntity> _demoNotifications = [
    NotificationEntity(
      id: 'notif-1',
      title: 'Welcome to AutoLocation',
      message: 'Your account is ready. Browse 1,050+ vehicles with or without chauffeur.',
      channel: 'IN_APP',
      read: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    NotificationEntity(
      id: 'notif-2',
      title: 'Stripe Test Mode Active',
      message: 'All payments and caution holds use Stripe Test Mode for safe checkout.',
      channel: 'IN_APP',
      read: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  @override
  Future<List<NotificationEntity>> getMyNotifications() async {
    try {
      final response = await _apiClient.dio.get<List<dynamic>>('/api/v1/notifications/me');
      final list = response.data ?? const [];
      return list.map((raw) {
        final m = Map<String, dynamic>.from(raw as Map);
        return NotificationEntity(
          id: m['id']?.toString() ?? '',
          bookingId: m['bookingId']?.toString(),
          title: m['title']?.toString() ?? 'Notification',
          message: m['message']?.toString() ?? '',
          channel: m['channel']?.toString() ?? 'IN_APP',
          read: m['read'] as bool? ?? false,
          createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
        );
      }).toList();
    } on DioException {
      return List<NotificationEntity>.unmodifiable(_demoNotifications);
    }
  }

  @override
  Future<NotificationEntity> markAsRead(NotificationEntity notification) async {
    try {
      await _apiClient.dio.patch<Map<String, dynamic>>(
        '/api/v1/notifications/${notification.id}/read',
      );
    } on DioException {
      // Offline demo mode fallback
    }
    final updated = notification.copyWith(read: true);
    final idx = _demoNotifications.indexWhere((n) => n.id == notification.id);
    if (idx != -1) {
      _demoNotifications[idx] = updated;
    }
    return updated;
  }
}
