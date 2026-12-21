import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../blocs/notification/notification_bloc.dart';
import '../themes/app_theme.dart';
import 'my_bookings_screen.dart';
import 'notifications_screen.dart';
import 'profile_kyc_screen.dart';
import 'vehicle_search_screen.dart';

/// Main 4-tab Client App shell connecting Screens 2, 5, 6, and 7.
class ClientHomeShell extends StatefulWidget {
  const ClientHomeShell({super.key, required this.session});

  final AuthSession session;

  @override
  State<ClientHomeShell> createState() => _ClientHomeShellState();
}

class _ClientHomeShellState extends State<ClientHomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(const NotificationsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      VehicleSearchScreen(session: widget.session),
      const MyBookingsScreen(),
      const NotificationsScreen(),
      ProfileKycScreen(session: widget.session),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, notifState) {
          final unread = notifState.unreadCount;

          return NavigationBar(
            backgroundColor: AppColors.slateSurface,
            indicatorColor: AppColors.electricCobalt.withValues(alpha: 0.25),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.directions_car_outlined),
                selectedIcon: Icon(Icons.directions_car),
                label: 'Explore',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Bookings',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications),
                ),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.verified_user_outlined),
                selectedIcon: Icon(Icons.verified_user),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
