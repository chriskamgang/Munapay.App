import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../main_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  Future<void> _login() async {
    final numeros = _phoneController.text.trim();
    final password = _passwordController.text;

    if (numeros.isEmpty) {
      setState(() => _error = 'Veuillez entrer votre numéro');
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = 'Veuillez entrer votre mot de passe');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final res = await ApiService.login(numeros, password);
      if (!mounted) return;

      if (res['error'] != null) {
        setState(() { _error = res['error']; _loading = false; });
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Erreur de connexion au serveur'; _loading = false; });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Logo
              const Center(
                child: Text(
                  'MunaPay',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Connectez-vous à votre compte',
                  style: TextStyle(color: AppTheme.textGrey, fontSize: 15),
                ),
              ),

              const SizedBox(height: 48),

              // Phone
              const Text('Numéro de téléphone', style: TextStyle(color: AppTheme.textWhite, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: const BoxDecoration(
                        border: Border(right: BorderSide(color: Colors.white12)),
                      ),
                      child: const Text('+237', style: TextStyle(color: AppTheme.textWhite, fontSize: 16, fontWeight: FontWeight.w500)),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ],
                        style: const TextStyle(color: AppTheme.textWhite, fontSize: 16, letterSpacing: 1.2),
                        decoration: const InputDecoration(
                          hintText: '6XX XX XX XX',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16),
                          fillColor: Colors.transparent,
                          filled: true,
                        ),
                        onChanged: (_) { if (_error != null) setState(() => _error = null); },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Password
              const Text('Mot de passe', style: TextStyle(color: AppTheme.textWhite, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Votre mot de passe',
                  prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.textGrey),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppTheme.textGrey),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                onChanged: (_) { if (_error != null) setState(() => _error = null); },
              ),

              const SizedBox(height: 12),

              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                  },
                  child: const Text(
                    'Mot de passe oublié ?',
                    style: TextStyle(color: AppTheme.primaryColor, fontSize: 14),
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
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Se connecter'),
                ),
              ),

              const SizedBox(height: 32),

              // Signup link
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
                  },
                  child: RichText(
                    text: const TextSpan(
                      text: 'Pas de compte ? ',
                      style: TextStyle(color: AppTheme.textGrey, fontSize: 15),
                      children: [
                        TextSpan(
                          text: 'S\'inscrire',
                          style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
