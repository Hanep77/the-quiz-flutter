import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/neo_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Consumer<AuthProvider>(
            builder: (context, auth, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                // Header
                NeoBox(
                  color: NeoColors.secondary,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Text('📝', style: TextStyle(fontSize: 36)),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('QUIZ APP',
                              style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1)),
                          Text('Masuk ke akunmu',
                              style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                NeoTextField(
                  controller: _emailCtrl,
                  label: 'EMAIL',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                NeoTextField(
                  controller: _passCtrl,
                  label: 'PASSWORD',
                  obscureText: _obscure,
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),

                if (auth.status == AuthStatus.error) ...[
                  const SizedBox(height: 12),
                  NeoBox(
                    color: NeoColors.accent.withOpacity(0.15),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shadowOffset: 2,
                    child: Row(children: [
                      const Icon(Icons.error_outline, color: NeoColors.accent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(auth.errorMessage ?? '',
                          style: const TextStyle(color: NeoColors.accent))),
                    ]),
                  ),
                ],

                const SizedBox(height: 24),
                NeoButton(
                  label: 'MASUK',
                  icon: Icons.login,
                  isLoading: auth.status == AuthStatus.loading,
                  onPressed: auth.status == AuthStatus.loading ? null : _login,
                ),
                const SizedBox(height: 12),
                NeoButton(
                  label: 'BELUM PUNYA AKUN? DAFTAR',
                  color: NeoColors.surface,
                  textColor: NeoColors.textDark,
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
  }
}
