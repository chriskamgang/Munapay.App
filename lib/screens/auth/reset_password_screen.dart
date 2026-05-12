import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String numeros;
  final String code;

  const ResetPasswordScreen({super.key, required this.numeros, required this.code});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  Future<void> _reset() async {
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (password.isEmpty) {
      setState(() => _error = 'Veuillez entrer un mot de passe');
      return;
    }
    if (password.length < 4) {
      setState(() => _error = 'Le mot de passe doit avoir au moins 4 caractères');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Les mots de passe ne correspondent pas');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final res = await ApiService.resetPassword(widget.numeros, widget.code, password);
      if (!mounted) return;

      if (res['error'] != null) {
        setState(() { _error = res['error']; _loading = false; });
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mot de passe réinitialisé ! Connectez-vous'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Erreur de connexion au serveur'; _loading = false; });
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            const Text(
              'Nouveau mot de passe',
              style: TextStyle(color: AppTheme.textWhite, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choisissez votre nouveau mot de passe',
              style: TextStyle(color: AppTheme.textGrey, fontSize: 15),
            ),

            const SizedBox(height: 36),

            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Nouveau mot de passe',
                prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textGrey),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppTheme.textGrey),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              onChanged: (_) { if (_error != null) setState(() => _error = null); },
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _confirmController,
              obscureText: _obscureConfirm,
              style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Confirmer le mot de passe',
                prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textGrey),
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: AppTheme.textGrey),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppTheme.errorColor, fontSize: 13)),
            ],

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _reset,
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Réinitialiser'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
