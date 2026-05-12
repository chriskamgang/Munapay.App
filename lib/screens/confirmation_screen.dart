import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../config/constants.dart';
import '../models/transaction.dart';
import '../utils/validators.dart';

class ConfirmationScreen extends StatelessWidget {
  final Transaction transaction;

  const ConfirmationScreen({super.key, required this.transaction});

  Color get _statusColor {
    switch (transaction.status) {
      case TransactionStatus.success:
        return AppTheme.successColor;
      case TransactionStatus.pending:
      case TransactionStatus.processing:
        return AppTheme.mtnMomo;
      case TransactionStatus.failed:
        return AppTheme.errorColor;
    }
  }

  IconData get _statusIcon {
    switch (transaction.status) {
      case TransactionStatus.success:
        return Icons.check_circle;
      case TransactionStatus.pending:
      case TransactionStatus.processing:
        return Icons.access_time;
      case TransactionStatus.failed:
        return Icons.cancel;
    }
  }

  String get _statusTitle {
    switch (transaction.status) {
      case TransactionStatus.success:
        return 'Recharge réussie !';
      case TransactionStatus.pending:
      case TransactionStatus.processing:
        return 'Recharge en cours';
      case TransactionStatus.failed:
        return 'Échec de la recharge';
    }
  }

  String get _statusMessage {
    switch (transaction.status) {
      case TransactionStatus.success:
        return 'Le crédit a été envoyé avec succès';
      case TransactionStatus.pending:
      case TransactionStatus.processing:
        return 'Votre demande est en cours de traitement. Veuillez confirmer le paiement sur votre téléphone.';
      case TransactionStatus.failed:
        return 'Une erreur est survenue. Veuillez réessayer.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Status icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _statusIcon,
                  color: _statusColor,
                  size: 56,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                _statusTitle,
                style: const TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _statusMessage,
                style: const TextStyle(
                  color: AppTheme.textGrey,
                  fontSize: 15,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 36),

              // Transaction details card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Bénéficiaire',
                      value: '+237 ${Validators.formatPhoneNumber(transaction.recipientNumber)}',
                    ),
                    const Divider(color: Colors.white12, height: 24),
                    _DetailRow(
                      label: 'Payeur',
                      value: '+237 ${Validators.formatPhoneNumber(transaction.senderNumber)}',
                    ),
                    const Divider(color: Colors.white12, height: 24),
                    _DetailRow(
                      label: 'Montant',
                      value: '${transaction.amount} ${AppConstants.currency}',
                      valueColor: AppTheme.primaryColor,
                    ),
                    const Divider(color: Colors.white12, height: 24),
                    _DetailRow(
                      label: 'Paiement',
                      value: transaction.paymentMethodLabel,
                    ),
                    const Divider(color: Colors.white12, height: 24),
                    _DetailRow(
                      label: 'Référence',
                      value: transaction.reference,
                    ),
                    const Divider(color: Colors.white12, height: 24),
                    _DetailRow(
                      label: 'Date',
                      value: _formatDate(transaction.createdAt),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Back to home
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  child: const Text('Retour à l\'accueil'),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    // TODO: Share receipt
                  },
                  child: const Text(
                    'Partager le reçu',
                    style: TextStyle(color: AppTheme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textGrey,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppTheme.textWhite,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
