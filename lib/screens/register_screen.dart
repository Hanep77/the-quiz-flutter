import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/neo_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoColors.background,
      appBar: neoAppBar('DAFTAR AKUN'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Consumer<AuthProvider>(
            builder: (context, auth, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header banner
                NeoBox(
                  color: NeoColors.success,
                  child: Row(children: const [
                    Text('🎉', style: TextStyle(fontSize: 36)),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('BUAT AKUN BARU',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5)),
                          Text('Gratis & langsung bisa main quiz!',
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 28),

                NeoTextField(controller: _nameCtrl, label: 'NAMA LENGKAP'),
                const SizedBox(height: 16),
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
                    icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                        color: NeoColors.textMuted),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),

                // Error box
                if (auth.status == AuthStatus.error) ...[
                  const SizedBox(height: 14),
                  NeoBox(
                    color: NeoColors.accent.withOpacity(0.12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    shadowOffset: 2,
                    child: Row(children: [
                      const Icon(Icons.error_outline,
                          color: NeoColors.accent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(auth.errorMessage ?? '',
                            style:
                                const TextStyle(color: NeoColors.accent)),
                      ),
                    ]),
                  ),
                ],

                const SizedBox(height: 28),
                NeoButton(
                  label: 'DAFTAR SEKARANG',
                  icon: Icons.person_add_rounded,
                  color: NeoColors.primary,
                  isLoading: auth.status == AuthStatus.loading,
                  onPressed:
                      auth.status == AuthStatus.loading ? null : _register,
                ),
                const SizedBox(height: 12),
                NeoButton(
                  label: 'SUDAH PUNYA AKUN? MASUK',
                  color: NeoColors.surface,
                  textColor: NeoColors.textDark,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _register() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua field wajib diisi')));
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
        _nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text);
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
  }
}
