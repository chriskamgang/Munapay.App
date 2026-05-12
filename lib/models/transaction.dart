enum TransactionStatus { pending, processing, success, failed }

enum PaymentMethod { mobileMoney, orangeMoney }

class Transaction {
  final int id;
  final String recipientNumber;
  final String senderNumber;
  final int amount;
  final String type;
  final PaymentMethod paymentMethod;
  final TransactionStatus status;
  final DateTime createdAt;
  final String? forfaitNom;

  Transaction({
    required this.id,
    required this.recipientNumber,
    required this.senderNumber,
    required this.amount,
    required this.type,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.forfaitNom,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? 0,
      recipientNumber: json['receiver'] ?? '',
      senderNumber: json['sender'] ?? '',
      amount: json['montant'] ?? 0,
      type: json['type'] ?? 'credit',
      paymentMethod: json['payment_method'] == 'om'
          ? PaymentMethod.orangeMoney
          : PaymentMethod.mobileMoney,
      status: _parseStatus(json['status']),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      forfaitNom: json['forfait_nom'],
    );
  }

  static TransactionStatus _parseStatus(String? s) {
    switch (s) {
      case 'processing':
        return TransactionStatus.processing;
      case 'success':
        return TransactionStatus.success;
      case 'failed':
        return TransactionStatus.failed;
      default:
        return TransactionStatus.pending;
    }
  }

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case PaymentMethod.mobileMoney:
        return 'MTN Mobile Money';
      case PaymentMethod.orangeMoney:
        return 'Orange Money';
    }
  }

  String get statusLabel {
    switch (status) {
      case TransactionStatus.pending:
        return 'En attente';
      case TransactionStatus.processing:
        return 'En cours';
      case TransactionStatus.success:
        return 'Réussi';
      case TransactionStatus.failed:
        return 'Échoué';
    }
  }

  String get reference => 'TXN$id';
}
