import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/api_client.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/vehicle_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/vehicle_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/vehicle_search/vehicle_search_bloc.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/vehicle_search_screen.dart';
import 'presentation/themes/app_theme.dart';

void main() {
  final apiClient = ApiClient();
  runApp(AutoLocationApp(
    authRepository: AuthRepositoryImpl(apiClient),
    vehicleRepository: VehicleRepositoryImpl(apiClient),
  ));
}

class AutoLocationApp extends StatelessWidget {
  const AutoLocationApp({
    super.key,
    required this.authRepository,
    required this.vehicleRepository,
  });

  final AuthRepository authRepository;
  final VehicleRepository vehicleRepository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => AuthBloc(authRepository)),
        BlocProvider<VehicleSearchBloc>(
          create: (_) => VehicleSearchBloc(vehicleRepository),
        ),
      ],
      child: MaterialApp(
        title: 'DEVMOB-AutoLocation',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return VehicleSearchScreen(session: state.session);
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
