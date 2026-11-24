import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/components/fresho_logo.dart';
import '../../../../core/components/fresho_network_image.dart';
import '../../../../core/components/primary_pill_button.dart';
import '../../../../core/constants/app_image_urls.dart';
import '../../../../core/theme/app_colors.dart';
import 'home_page.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  void _goToHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              _goToHome(context);
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.rottenRed,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const FreshoLogo(),
                  const SizedBox(height: 20),
                  const Text(
                    'Cek kesegaran,\nlebih yakin!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pindai buahmu dan temukan\nkondisinya dalam hitungan detik.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 240,
                        height: 240,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceCream,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const FreshoNetworkImage(
                        imageUrl: AppImageUrls.loginHeroFruits,
                        width: 230,
                        height: 230,
                        borderRadius: 115,
                      ),
                    ],
                  ),
                  const Spacer(),
                  PrimaryPillButton(
                    label: 'Lanjutkan dengan Google',
                    isLoading: isLoading,
                    leadingIcon: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceWhite,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'G',
                        style: TextStyle(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    onPressed: () {
                      context.read<AuthBloc>().add(GoogleSignInRequested());
                    },
                  ),
                  const SizedBox(height: 8),
                  // Tombol preview cepat untuk menguji UI tanpa menunggu OAuth
                  TextButton(
                    onPressed: () => _goToHome(context),
                    child: const Text(
                      'Masuk sebagai Tamu (Preview UI)',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dengan melanjutkan, kamu menyetujui\nSyarat & Ketentuan dan Kebijakan Privasi kami.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}