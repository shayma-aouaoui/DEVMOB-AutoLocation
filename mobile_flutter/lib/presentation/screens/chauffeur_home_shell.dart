import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../blocs/notification/notification_bloc.dart';
import '../themes/app_theme.dart';
import 'chauffeur_missions_screen.dart';
import 'notifications_screen.dart';
import 'profile_kyc_screen.dart';

/// Dual-role shell rendered when the authenticated user has role == CHAUFFEUR.
class ChauffeurHomeShell extends StatefulWidget {
  const ChauffeurHomeShell({super.key, required this.session});

  final AuthSession session;

  @override
  State<ChauffeurHomeShell> createState() => _ChauffeurHomeShellState();
}

class _ChauffeurHomeShellState extends State<ChauffeurHomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(const NotificationsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      ChauffeurMissionsScreen(session: widget.session),
      const NotificationsScreen(),
      ProfileKycScreen(session: widget.session),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.slateSurface,
        indicatorColor: AppColors.emeraldAccent.withValues(alpha: 0.25),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.drive_eta_outlined),
            selectedIcon: Icon(Icons.drive_eta),
            label: 'Missions',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
