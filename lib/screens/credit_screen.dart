import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../config/constants.dart';
import '../utils/validators.dart';
import '../widgets/amount_button.dart';
import '../widgets/phone_input.dart';
import 'payment_screen.dart';

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> {
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  int? _selectedAmount;
  String? _phoneError;
  String? _amountError;

  void _selectAmount(int amount) {
    setState(() {
      _selectedAmount = amount;
      _amountController.text = amount.toString();
      _amountError = null;
    });
  }

  void _proceed() {
    setState(() {
      _phoneError = Validators.validatePhoneNumber(_phoneController.text);
      _amountError = Validators.validateAmount(
        _selectedAmount?.toString() ?? _amountController.text,
      );
    });

    if (_phoneError != null || _amountError != null) return;

    final amount = _selectedAmount ?? int.parse(_amountController.text);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          recipientNumber: _phoneController.text,
          amount: amount,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              const Text(
                'Crédit',
                style: TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 24),

              // Blue banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryColor, Color(0xFF1A8FCC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.sim_card, color: Colors.white, size: 40),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Crédit Blue',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Rechargez en quelques secondes',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Phone number
              const Text(
                'Numéro du bénéficiaire',
                style: TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              PhoneInput(
                controller: _phoneController,
                errorText: _phoneError,
                onChanged: (_) {
                  if (_phoneError != null) {
                    setState(() => _phoneError = null);
                  }
                },
              ),

              const SizedBox(height: 24),

              // Quick amounts
              const Text(
                'Montant',
                style: TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: AppConstants.quickAmounts.map((amount) {
                  return AmountButton(
                    amount: amount,
                    isSelected: _selectedAmount == amount,
                    onTap: () => _selectAmount(amount),
                  );
                }).toList(),
              ),

              const SizedBox(height: 14),

              // Custom amount
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _selectedAmount = null;
                    _amountError = null;
                  });
                },
                style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Ou saisissez un montant...',
                  suffixText: AppConstants.currency,
                  suffixStyle: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                  errorText: _amountError,
                ),
              ),

              const SizedBox(height: 32),

              // Buy button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _proceed,
                  child: const Text('Acheter du crédit'),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
