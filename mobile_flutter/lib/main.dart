import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/api_client.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/booking_repository_impl.dart';
import 'data/repositories/chauffeur_repository_impl.dart';
import 'data/repositories/notification_repository_impl.dart';
import 'data/repositories/payment_repository_impl.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'data/repositories/vehicle_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/booking_repository.dart';
import 'domain/repositories/chauffeur_repository.dart';
import 'domain/repositories/notification_repository.dart';
import 'domain/repositories/payment_repository.dart';
import 'domain/repositories/profile_repository.dart';
import 'domain/repositories/vehicle_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/booking/booking_bloc.dart';
import 'presentation/blocs/chauffeur/chauffeur_bloc.dart';
import 'presentation/blocs/notification/notification_bloc.dart';
import 'presentation/blocs/profile/profile_bloc.dart';
import 'presentation/blocs/vehicle_search/vehicle_search_bloc.dart';
import 'presentation/screens/chauffeur_home_shell.dart';
import 'presentation/screens/client_home_shell.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/themes/app_theme.dart';

void main() {
  final apiClient = ApiClient();
  runApp(AutoLocationApp(
    authRepository: AuthRepositoryImpl(apiClient),
    vehicleRepository: VehicleRepositoryImpl(apiClient),
    bookingRepository: BookingRepositoryImpl(apiClient),
    paymentRepository: PaymentRepositoryImpl(apiClient),
    notificationRepository: NotificationRepositoryImpl(apiClient),
    profileRepository: ProfileRepositoryImpl(apiClient),
    chauffeurRepository: ChauffeurRepositoryImpl(apiClient),
  ));
}

class AutoLocationApp extends StatelessWidget {
  const AutoLocationApp({
    super.key,
    required this.authRepository,
    required this.vehicleRepository,
    required this.bookingRepository,
    required this.paymentRepository,
    required this.notificationRepository,
    required this.profileRepository,
    required this.chauffeurRepository,
  });

  final AuthRepository authRepository;
  final VehicleRepository vehicleRepository;
  final BookingRepository bookingRepository;
  final PaymentRepository paymentRepository;
  final NotificationRepository notificationRepository;
  final ProfileRepository profileRepository;
  final ChauffeurRepository chauffeurRepository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => AuthBloc(authRepository)),
        BlocProvider<VehicleSearchBloc>(
          create: (_) => VehicleSearchBloc(vehicleRepository),
        ),
        BlocProvider<BookingBloc>(
          create: (_) => BookingBloc(
            bookingRepository: bookingRepository,
            paymentRepository: paymentRepository,
          ),
        ),
        BlocProvider<NotificationBloc>(
          create: (_) => NotificationBloc(notificationRepository),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => ProfileBloc(profileRepository),
        ),
        BlocProvider<ChauffeurBloc>(
          create: (_) => ChauffeurBloc(chauffeurRepository),
        ),
      ],
      child: MaterialApp(
        title: 'DEVMOB-AutoLocation',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              if (state.session.user.role == 'CHAUFFEUR') {
                return ChauffeurHomeShell(session: state.session);
              }
              return ClientHomeShell(session: state.session);
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
