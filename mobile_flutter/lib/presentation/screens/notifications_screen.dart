import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/notification/notification_bloc.dart';
import '../themes/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(const NotificationsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.notifications.isEmpty) {
            return const Center(
              child: Text(
                'You are all caught up!',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.notifications.length,
            itemBuilder: (context, index) {
              final item = state.notifications[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    item.read
                        ? Icons.notifications_none
                        : Icons.notifications_active,
                    color: item.read
                        ? AppColors.textSecondary
                        : AppColors.electricCobalt,
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: item.read ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.message,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  trailing: item.read
                      ? const Icon(
                          Icons.done_all,
                          size: 18,
                          color: AppColors.emeraldAccent,
                        )
                      : Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.electricCobalt,
                            shape: BoxShape.circle,
                          ),
                        ),
                  onTap: item.read
                      ? null
                      : () => context
                          .read<NotificationBloc>()
                          .add(NotificationMarkedRead(item)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
