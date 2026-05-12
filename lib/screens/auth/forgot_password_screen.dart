import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phoneController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _requestOtp() async {
    final numeros = _phoneController.text.trim();
    if (numeros.isEmpty || numeros.length < 9) {
      setState(() => _error = 'Veuillez entrer un numéro valide');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final res = await ApiService.requestOtp(numeros);
      if (!mounted) return;

      if (res['error'] != null) {
        setState(() { _error = res['error']; _loading = false; });
      } else {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => OtpScreen(numeros: numeros, isReset: true),
        ));
        setState(() => _loading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Erreur de connexion au serveur'; _loading = false; });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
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
              'Mot de passe oublié',
              style: TextStyle(color: AppTheme.textWhite, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Entrez votre numéro pour recevoir un code de réinitialisation',
              style: TextStyle(color: AppTheme.textGrey, fontSize: 15),
            ),

            const SizedBox(height: 36),

            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _error != null ? AppTheme.errorColor : Colors.white12),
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
                      style: const TextStyle(color: AppTheme.textWhite, fontSize: 18, letterSpacing: 1.5),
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

            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppTheme.errorColor, fontSize: 13)),
            ],

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _requestOtp,
                child: _loading
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Envoyer le code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
