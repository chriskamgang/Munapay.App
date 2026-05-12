import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../config/constants.dart';
import '../models/transaction.dart';
import '../utils/validators.dart';

class ReceiptScreen extends StatelessWidget {
  final Transaction transaction;

  const ReceiptScreen({super.key, required this.transaction});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reçu'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Receipt card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      transaction.statusLabel,
                      style: TextStyle(
                        color: _statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Amount
                  Text(
                    '${transaction.amount} ${AppConstants.currency}',
                    style: const TextStyle(
                      color: AppTheme.textWhite,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 28),

                  _ReceiptRow(
                    label: 'Bénéficiaire',
                    value: '+237 ${Validators.formatPhoneNumber(transaction.recipientNumber)}',
                  ),
                  _ReceiptRow(
                    label: 'Payeur',
                    value: '+237 ${Validators.formatPhoneNumber(transaction.senderNumber)}',
                  ),
                  _ReceiptRow(
                    label: 'Moyen de paiement',
                    value: transaction.paymentMethodLabel,
                  ),
                  _ReceiptRow(
                    label: 'Référence',
                    value: transaction.reference,
                  ),
                  _ReceiptRow(
                    label: 'Date',
                    value: _formatDate(transaction.createdAt),
                    showDivider: false,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Share button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Share receipt
                },
                icon: const Icon(Icons.share),
                label: const Text('Partager le reçu'),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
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
                style: const TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(color: Colors.white12, height: 0),
      ],
    );
  }
}
