import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../config/constants.dart';
import '../models/forfait.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../utils/validators.dart';
import '../widgets/phone_input.dart';
import 'confirmation_screen.dart';

class ForfaitPurchaseScreen extends StatefulWidget {
  final Forfait forfait;

  const ForfaitPurchaseScreen({super.key, required this.forfait});

  @override
  State<ForfaitPurchaseScreen> createState() => _ForfaitPurchaseScreenState();
}

class _ForfaitPurchaseScreenState extends State<ForfaitPurchaseScreen> {
  final _beneficiaireController = TextEditingController();
  final _payeurController = TextEditingController();
  String? _beneficiaireError;
  String? _payeurError;
  String? _detectedOperator;
  bool _processing = false;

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
      _payeurController.text = num;
      setState(() => _detectedOperator = Validators.detectOperator(num));
    }
  }

  Future<void> _submit() async {
    setState(() {
      _beneficiaireError = Validators.validatePhoneNumber(_beneficiaireController.text);
      _payeurError = _payeurController.text.isEmpty ? 'Veuillez entrer un numéro' : null;
    });

    if (_beneficiaireError != null || _payeurError != null) return;

    if (_detectedOperator == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Numéro du payeur invalide (MTN ou Orange requis)'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_processing) return;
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
              Text('Activation en cours...', style: TextStyle(color: AppTheme.textWhite, fontSize: 18, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Text('Veuillez confirmer le paiement\nsur votre téléphone', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textGrey, fontSize: 14)),
            ],
          ),
        ),
      ),
    );

    try {
      final result = await ApiService.buyForfait(
        sender: _payeurController.text,
        receiver: _beneficiaireController.text,
        forfaitId: widget.forfait.id.toString(),
        montant: widget.forfait.price,
      );

      if (!mounted) return;
      Navigator.of(context).pop();

      final txData = result['transaction'];
      final transaction = txData != null
          ? Transaction.fromJson(txData)
          : Transaction(
              id: result['id'] ?? 0,
              recipientNumber: _beneficiaireController.text,
              senderNumber: _payeurController.text,
              amount: widget.forfait.price,
              type: 'forfait',
              paymentMethod: _detectedOperator == 'om' ? PaymentMethod.orangeMoney : PaymentMethod.mobileMoney,
              status: TransactionStatus.pending,
              createdAt: DateTime.now(),
              forfaitNom: widget.forfait.name,
            );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ConfirmationScreen(transaction: transaction)),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _processing = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}'), backgroundColor: AppTheme.errorColor),
      );
    }
  }

  @override
  void dispose() {
    _beneficiaireController.dispose();
    _payeurController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acheter un forfait'),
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
            // Forfait selected
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.wifi, color: AppTheme.primaryColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.forfait.name, style: const TextStyle(color: AppTheme.textWhite, fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('${widget.forfait.description} • ${widget.forfait.duration}', style: const TextStyle(color: AppTheme.textGrey, fontSize: 13)),
                      ],
                    ),
                  ),
                  Text('${widget.forfait.price} F', style: const TextStyle(color: AppTheme.primaryColor, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Beneficiaire
            const Text('Numéro de téléphone du bénéficiaire', style: TextStyle(color: AppTheme.textWhite, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            PhoneInput(
              controller: _beneficiaireController,
              errorText: _beneficiaireError,
              onChanged: (_) {
                if (_beneficiaireError != null) setState(() => _beneficiaireError = null);
              },
            ),

            const SizedBox(height: 24),

            // Payeur
            const Text('Numéro du payeur', style: TextStyle(color: AppTheme.textWhite, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: PhoneInput(
                    controller: _payeurController,
                    errorText: _payeurError,
                    onChanged: (val) {
                      if (_payeurError != null) setState(() => _payeurError = null);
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
                  Text('${widget.forfait.price}', style: const TextStyle(color: AppTheme.textWhite, fontSize: 16)),
                  Text(AppConstants.currency, style: const TextStyle(color: AppTheme.primaryColor, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 36),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Acheter mon forfait'),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
