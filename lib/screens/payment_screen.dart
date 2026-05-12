import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../config/constants.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../utils/validators.dart';
import '../widgets/phone_input.dart';
import 'confirmation_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String recipientNumber;
  final int amount;

  const PaymentScreen({
    super.key,
    required this.recipientNumber,
    required this.amount,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _senderController = TextEditingController();
  String? _detectedOperator;
  bool _processing = false;
  String? _senderError;

  @override
  void initState() {
    super.initState();
    _loadUserNumber();
  }

  Future<void> _loadUserNumber() async {
    final user = await ApiService.getUser();
    if (user != null && mounted) {
      String num = user['numeros'] ?? '';
      // Remove 237 prefix for display (API will re-add it)
      if (num.startsWith('237') && num.length > 9) {
        num = num.substring(3);
      }
      _senderController.text = num;
      setState(() => _detectedOperator = Validators.detectOperator(num));
    }
  }

  @override
  void dispose() {
    _senderController.dispose();
    super.dispose();
  }

  Future<void> _confirmPayment() async {
    if (_processing) return;

    if (_senderController.text.isEmpty) {
      setState(() => _senderError = 'Veuillez entrer le numéro du payeur');
      return;
    }

    if (_detectedOperator == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Numéro du payeur invalide (MTN ou Orange requis)'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    _processing = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 50, height: 50, child: CircularProgressIndicator(color: AppTheme.primaryColor, strokeWidth: 3)),
              SizedBox(height: 20),
              Text('Traitement en cours...', style: TextStyle(color: AppTheme.textWhite, fontSize: 18, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Text('Veuillez confirmer le paiement\nsur votre téléphone', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textGrey, fontSize: 14)),
            ],
          ),
        ),
      ),
    );

    try {
      final sender = _senderController.text;

      final result = await ApiService.buyCredit(
        sender: sender,
        receiver: widget.recipientNumber,
        montant: widget.amount,
        paymentMethod: _detectedOperator == 'om' ? 'om' : 'momo',
      );

      if (!mounted) return;
      Navigator.of(context).pop();

      final txData = result['transaction'];
      final transaction = txData != null
          ? Transaction.fromJson(txData)
          : Transaction(
              id: result['id'] ?? 0,
              recipientNumber: widget.recipientNumber,
              senderNumber: sender,
              amount: widget.amount,
              type: 'credit',
              paymentMethod: _detectedOperator == 'om' ? PaymentMethod.orangeMoney : PaymentMethod.mobileMoney,
              status: TransactionStatus.pending,
              createdAt: DateTime.now(),
            );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(transaction: transaction),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _processing = false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Résumé',
                    style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${widget.amount} ${AppConstants.currency}',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.phone_android, color: AppTheme.textGrey, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '+237 ${Validators.formatPhoneNumber(widget.recipientNumber)}',
                        style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sender number with auto-detected operator
            const Text(
              'Numéro du payeur',
              style: TextStyle(color: AppTheme.textWhite, fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: PhoneInput(
                    controller: _senderController,
                    errorText: _senderError,
                    onChanged: (val) {
                      if (_senderError != null) setState(() => _senderError = null);
                      setState(() => _detectedOperator = Validators.detectOperator(val));
                    },
                  ),
                ),
                if (_detectedOperator != null) ...[
                  const SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      _detectedOperator == 'om' ? 'assets/images/orange_money.png' : 'assets/images/mtn_momo.jpeg',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 24),

            // Montant (read-only)
            const Text('Montant', style: TextStyle(color: AppTheme.textWhite, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${widget.amount}', style: const TextStyle(color: AppTheme.textWhite, fontSize: 16)),
                  Text(AppConstants.currency, style: const TextStyle(color: AppTheme.primaryColor, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 36),

            // Confirm button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmPayment,
                child: Text(
                  'Payer ${widget.amount} ${AppConstants.currency}',
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
