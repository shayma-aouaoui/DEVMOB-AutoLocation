import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../themes/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  bool _isRegisterMode = false;
  String _selectedRole = 'CLIENT';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<AuthBloc>();
    if (_isRegisterMode) {
      bloc.add(AuthRegisterRequested(
        email: _emailController.text,
        password: _passwordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        role: _selectedRole,
      ));
    } else {
      bloc.add(AuthLoginRequested(
        email: _emailController.text,
        password: _passwordController.text,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  final errorMessage = state is AuthUnauthenticated
                      ? state.errorMessage
                      : null;

                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.directions_car_rounded,
                          size: 56,
                          color: AppColors.electricCobalt,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'AutoLocation',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textLightPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Premium Vehicle Rental • With & Without Chauffeur',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.dangerCrimson.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.dangerCrimson),
                            ),
                            child: Text(
                              errorMessage,
                              style: const TextStyle(color: AppColors.textLightPrimary),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_isRegisterMode) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _firstNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'First Name',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _lastNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Last Name',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'CLIENT',
                                label: Text('Client'),
                                icon: Icon(Icons.person),
                              ),
                              ButtonSegment(
                                value: 'CHAUFFEUR',
                                label: Text('Chauffeur'),
                                icon: Icon(Icons.drive_eta),
                              ),
                            ],
                            selected: {_selectedRole},
                            onSelectionChanged: (values) {
                              setState(() => _selectedRole = values.first);
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          key: const Key('email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('password_field'),
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                          validator: (v) => (v == null || v.length < 8)
                              ? 'Minimum 8 characters'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          key: const Key('submit_auth_button'),
                          onPressed: isLoading ? null : _submit,
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.pureWhite,
                                  ),
                                )
                              : Text(_isRegisterMode ? 'Create Account' : 'Sign In'),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => setState(
                                    () => _isRegisterMode = !_isRegisterMode,
                                  ),
                          child: Text(
                            _isRegisterMode
                                ? 'Already have an account? Sign In'
                                : 'New to AutoLocation? Create Account',
                          ),
                        ),
                        const Divider(height: 28, color: AppColors.slateBorder),
                        OutlinedButton.icon(
                          key: const Key('demo_mode_button'),
                          onPressed: isLoading
                              ? null
                              : () => context
                                  .read<AuthBloc>()
                                  .add(const AuthDemoModeRequested()),
                          icon: const Icon(
                            Icons.bolt,
                            color: AppColors.emeraldAccent,
                          ),
                          label: const Text('Explore Fleet (Client Demo)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.emeraldAccent,
                            side: const BorderSide(color: AppColors.emeraldAccent),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          key: const Key('demo_chauffeur_button'),
                          onPressed: isLoading
                              ? null
                              : () => context.read<AuthBloc>().add(
                                    const AuthDemoModeRequested(role: 'CHAUFFEUR'),
                                  ),
                          icon: const Icon(
                            Icons.drive_eta,
                            color: AppColors.electricCobalt,
                          ),
                          label: const Text('Chauffeur Mode (Driver Demo)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.electricCobalt,
                            side: const BorderSide(color: AppColors.electricCobalt),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
