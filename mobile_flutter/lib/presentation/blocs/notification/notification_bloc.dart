import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/notification_entity.dart';
import '../../../domain/repositories/notification_repository.dart';

// --- Events ---
sealed class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

final class NotificationsRequested extends NotificationEvent {
  const NotificationsRequested();
}

final class NotificationMarkedRead extends NotificationEvent {
  const NotificationMarkedRead(this.notification);
  final NotificationEntity notification;

  @override
  List<Object?> get props => [notification];
}

// --- State ---
class NotificationState extends Equatable {
  const NotificationState({
    this.notifications = const [],
    this.loading = false,
  });

  final List<NotificationEntity> notifications;
  final bool loading;

  int get unreadCount => notifications.where((n) => !n.read).length;

  NotificationState copyWith({
    List<NotificationEntity>? notifications,
    bool? loading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [notifications, loading];
}

// --- BLoC ---
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc(this._repository) : super(const NotificationState()) {
    on<NotificationsRequested>(_onLoad);
    on<NotificationMarkedRead>(_onMarkRead);
  }

  final NotificationRepository _repository;

  Future<void> _onLoad(
    NotificationsRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(loading: true));
    final items = await _repository.getMyNotifications();
    emit(state.copyWith(notifications: items, loading: false));
  }

  Future<void> _onMarkRead(
    NotificationMarkedRead event,
    Emitter<NotificationState> emit,
  ) async {
    final updated = await _repository.markAsRead(event.notification);
    final nextList = state.notifications
        .map((n) => n.id == updated.id ? updated : n)
        .toList();
    emit(state.copyWith(notifications: nextList));
  }
}
