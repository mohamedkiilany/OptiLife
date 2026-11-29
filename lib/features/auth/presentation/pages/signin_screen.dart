import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // BlocListener / BlocBuilder / context.read
import 'package:go_router/go_router.dart';
import 'package:optilife_app/features/auth/cubit/auth_cubit.dart'; // AuthCubit + AuthState + AuthStatus
import 'package:optilife_app/features/wizard/cubit/selection_cubit.dart';
import 'package:optilife_app/core/router/app_router.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:optilife_app/features/auth/presentation/widgets/auth_form_widgets.dart';
import 'package:optilife_app/features/auth/presentation/widgets/auth_input_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(message),
        backgroundColor: AppColors.primaryTeal,
      ),
    );
  }

  bool get _emailLooksValid {
    final email = _emailController.text.trim();
    return email.contains('@') && email.contains('.');
  }

  void _submit() {
    if (!_emailLooksValid) {
      _snack('Enter a valid email address');
      return;
    }
    if (_passwordController.text.isEmpty) {
      _snack('Enter your password');
      return;
    }
    context.read<AuthCubit>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _forgotPassword() {
    if (!_emailLooksValid) {
      _snack('Type your email first, then tap Forgot password');
      return;
    }
    context.read<AuthCubit>().sendPasswordReset(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              BlocListener<AuthCubit, AuthState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status,
                listener: (context, state) {
                  switch (state.status) {
                    case AuthStatus.success:
                      final profile = state.profile;

                      if (profile != null) {
                        context.read<SelectionCubit>().loadFromProfile(profile);
                      }

                      context.go(
                        profile?.onboardingCompleted == true
                            ? AppRouter.home
                            : AppRouter.goal,
                      );

                    case AuthStatus.failure:
                    case AuthStatus.resetSent:
                    case AuthStatus.resetting:
                      _snack(state.message ?? '');

                    case AuthStatus.initial:
                    case AuthStatus.loading:
                      break;
                  }
                },
                child: const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
              // Container(
              //   width: double.infinity,
              //   padding: const EdgeInsets.symmetric(
              //     horizontal: 18,
              //     vertical: 16,
              //   ),
              //   decoration: BoxDecoration(
              //     gradient: const LinearGradient(
              //       begin: Alignment.topLeft,
              //       end: Alignment.bottomRight,
              //       colors: [Color(0xFFEAF8F1), Color(0xFFF2F5FF)],
              //     ),
              //     borderRadius: BorderRadius.circular(24),
              //     border: Border.all(color: AppColors.primaryGreen.withAlpha(28)),
              //   ),
              //   child:
              //    Row(
              //     children: [
              //       Container(
              //         width: 68,
              //         height: 68,
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius: BorderRadius.circular(20),
              //           boxShadow: [
              //             BoxShadow(
              //               color: AppColors.primaryGreen.withAlpha(25),
              //               blurRadius: 14,
              //               offset: const Offset(0, 5),
              //             ),
              //           ],
              //         ),
              //         clipBehavior: Clip.antiAlias,
              //         child: Image.asset(
              //           'assets/images/app_logo.jpg',
              //           fit: BoxFit.cover,
              //         ),
              //       ),
              //       const SizedBox(width: 16),
              //       Expanded(
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Text.rich(
              //               TextSpan(
              //                 children: [
              //                   TextSpan(
              //                     text: 'Opti',
              //                     style: TextStyle(color: AppColors.navy),
              //                   ),
              //                   TextSpan(
              //                     text: 'Life',
              //                     style: TextStyle(
              //                       color: AppColors.primaryGreen,
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //               style: const TextStyle(
              //                 fontSize: 27,
              //                 height: 1.1,
              //                 fontWeight: FontWeight.w800,
              //               ),
              //             ),
              //             const SizedBox(height: 5),
              //             const Text(
              //               'Your wellness, your way',
              //               style: TextStyle(
              //                 color: AppColors.muted,
              //                 fontSize: 13,
              //                 fontWeight: FontWeight.w500,
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              const SizedBox(height: 18),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Welcome back 👋',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sign in to continue your personalized wellness plan.',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 60),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE8EEE9)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D17243D),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    authFieldLabel('Email address'),
                    AuthInputField(
                      controller: _emailController,
                      hint: 'you@example.com',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 15),
                    authFieldLabel('Password'),
                    AuthInputField(
                      controller: _passwordController,
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscurePassword,
                      trailing: IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        color: const Color(0xFF718071),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: AppColors.primaryGreen,
                          onChanged: (v) =>
                              setState(() => _rememberMe = v ?? false),
                        ),
                        const Text(
                          'Remember me',
                          style: TextStyle(
                            color: AppColors.primaryTeal,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),

                        TextButton(
                          onPressed: _forgotPassword,
                          child: const Text(
                            'Forgot password?',
                            style: TextStyle(
                              color: AppColors.primaryTeal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) => AuthPrimaryButton(
                        label: 'Log In',
                        isLoading: state.status == AuthStatus.loading,
                        onPressed: _submit,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              // Row(
              //   children: [
              //     Expanded(
              //       child: Divider(color: AppColors.bgLight, thickness: 1),
              //     ),
              //     // Padding(
              //     //   padding: const EdgeInsets.symmetric(horizontal: 12),
              //     //   child: Text(
              //     //     'OR CONTINUE WITH',
              //     //     style: TextStyle(
              //     //       color: AppColors.muted,
              //     //       fontSize: 12,
              //     //       fontWeight: FontWeight.w600,
              //     //       letterSpacing: 0.5,
              //     //     ),
              //     //   ),
              //     // ),
              //     // Expanded(
              //     //   child: Divider(color: AppColors.bgLight, thickness: ),
              //     // ),
              //   ],
              // ),
              // Column(
              //   children: [
              //     SizedBox(
              //       width: double.infinity,
              //       height: 54,
              //       child: DecoratedBox(
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius: BorderRadius.circular(16),
              //           border: Border.all(color: AppColors.bgLight),
              //           boxShadow: const [
              //             BoxShadow(
              //               color: Color(0x0F000000),
              //               blurRadius: 10,
              //               offset: Offset(0, 4),
              //             ),
              //           ],
              //         ),
              //         child: ElevatedButton(
              //           onPressed: _signInWithGoogle,
              //           style: ElevatedButton.styleFrom(
              //             backgroundColor: Colors.white,
              //             shadowColor: Colors.transparent,
              //             elevation: 0,
              //             shape: RoundedRectangleBorder(
              //               borderRadius: BorderRadius.circular(16),
              //             ),
              //           ),
              //           child: Row(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: const [
              //               Icon(Icons.login, color: AppColors.navy, size: 20),
              //               SizedBox(width: 8),
              //               Text(
              //                 'Continue with Google',
              //                 style: TextStyle(
              //                   color: AppColors.navy,
              //                   fontSize: 16,
              //                   fontWeight: FontWeight.bold,
              //                 ),
              //               ),
              //             ],
              //           ),
              //         ),
              //       ),
              //     ),
              //   ],
              // ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account?",
                    style: TextStyle(color: AppColors.muted, fontSize: 20),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRouter.signup),
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        color: AppColors.primaryTeal,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
