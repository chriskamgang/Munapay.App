import '../config/constants.dart';

class Validators {
  static bool isValidCamtelNumber(String number) {
    final cleaned = number.replaceAll(RegExp(r'[\s\-]'), '');

    if (cleaned.length != 9) return false;
    if (!RegExp(r'^\d{9}$').hasMatch(cleaned)) return false;

    final prefix = cleaned.substring(0, 3);
    return AppConstants.camtelPrefixes.contains(prefix);
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un numéro';
    }
    if (!isValidCamtelNumber(value)) {
      return 'Numéro Blue invalide';
    }
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un montant';
    }
    final amount = int.tryParse(value);
    if (amount == null || amount < 100) {
      return 'Montant minimum: 100 FCFA';
    }
    if (amount > 50000) {
      return 'Montant maximum: 50 000 FCFA';
    }
    return null;
  }

  // Detect operator from phone number prefix
  // Orange: 69X, 655-659
  // MTN: 67X, 650-654, 68X
  static String? detectOperator(String number) {
    final cleaned = number.replaceAll(RegExp(r'[^0-9]'), '');
    String digits = cleaned;
    if (digits.startsWith('237')) digits = digits.substring(3);
    if (digits.length < 3) return null;

    final prefix2 = digits.substring(0, 2);
    final prefix3 = digits.substring(0, 3);

    if (prefix2 == '69') return 'om';
    if (['655', '656', '657', '658', '659'].contains(prefix3)) return 'om';
    if (prefix2 == '67' || prefix2 == '68') return 'momo';
    if (['650', '651', '652', '653', '654'].contains(prefix3)) return 'momo';

    return null;
  }

  static String formatPhoneNumber(String number) {
    var cleaned = number.replaceAll(RegExp(r'[\s\-]'), '');
    // Strip 237 prefix if present
    if (cleaned.startsWith('237') && cleaned.length > 9) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.length == 9) {
      return '${cleaned.substring(0, 3)} ${cleaned.substring(3, 5)} ${cleaned.substring(5, 7)} ${cleaned.substring(7)}';
    }
    return cleaned;
  }
}
