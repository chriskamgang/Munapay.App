import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../main_screen.dart';

class CreatePasswordScreen extends StatefulWidget {
  final String numeros;
  final String name;

  const CreatePasswordScreen({super.key, required this.numeros, required this.name});

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  Future<void> _create() async {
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
      // Step 1: Create the account with name, numeros, and password
      final signupResult = await ApiService.signup(
        widget.numeros,
        name: widget.name,
        password: password,
      );

      if (!mounted) return;

      if (signupResult['error'] != null) {
        setState(() { _error = signupResult['error']; _loading = false; });
        return;
      }

      // Step 2: Auto-login to get the access token
      final loginResult = await ApiService.login(widget.numeros, password);
      if (!mounted) return;

      final token = loginResult['accessKey'] ?? loginResult['access_key'];
      if (token != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (route) => false,
        );
      } else {
        setState(() { _error = loginResult['error'] ?? 'Erreur lors de la connexion'; _loading = false; });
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
              'Créer un mot de passe',
              style: TextStyle(color: AppTheme.textWhite, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choisissez un mot de passe pour sécuriser votre compte',
              style: TextStyle(color: AppTheme.textGrey, fontSize: 15),
            ),

            const SizedBox(height: 36),

            // Password
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textGrey),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppTheme.textGrey),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              onChanged: (_) { if (_error != null) setState(() => _error = null); },
            ),

            const SizedBox(height: 16),

            // Confirm password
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
                onPressed: _loading ? null : _create,
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Créer le compte'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
