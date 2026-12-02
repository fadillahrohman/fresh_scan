import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_assets.dart';
import 'home_page.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../components/google_sign_in_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const String _privacyUrl = 'https://policies.google.com/privacy';

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = _openGooglePolicy;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _openGooglePolicy;
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Future<void> _openGooglePolicy() async {
    final uri = Uri.parse(_privacyUrl);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka tautan Kebijakan Privasi.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const brandGreen = Color(0xFF00B159);

    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFE04F4F),
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          return Stack(
            // Fill the screen; otherwise the Stack shrinks to the content's
            // width and the wave stops short of the right edge.
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Image.asset(
                  AppAssets.greenWaveShape,
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Image.asset(
                        AppAssets.freshScanLogo,
                        height: 200,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Scan apel, jeruk, dan pisang. \n  Yuk, cek masih fresh atau nggak!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),  

                      const Spacer(),

                      Image.asset(
                        AppAssets.loginPageIllustration,
                        width: 350,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 24),

                      GoogleSignInButton(
                        isLoading: isLoading,
                        onPressed: () {
                          context.read<AuthBloc>().add(GoogleSignInRequested());
                        },
                      ),

                      const SizedBox(height: 16),

                      Text.rich(
                        TextSpan(
                          text: 'Dengan melanjutkan, kamu menyetujui\n',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF333333),
                          ),

                          children: [
                            TextSpan(
                              text: 'Syarat & Ketentuan',
                              recognizer: _termsRecognizer,
                              style: const TextStyle(
                                color: brandGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' dan '),
                            TextSpan(
                              text: 'Kebijakan Privasi',
                              recognizer: _privacyRecognizer,
                              style: const TextStyle(
                                color: brandGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' Google.'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                      const SizedBox(height: 64),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
