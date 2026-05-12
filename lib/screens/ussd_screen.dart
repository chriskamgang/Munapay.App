import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_theme.dart';

class UssdCode {
  final String title;
  final String code;
  final String description;

  const UssdCode({
    required this.title,
    required this.code,
    required this.description,
  });

  static List<UssdCode> all() {
    return const [
      UssdCode(title: 'Ouvrir le menu Blue', code: '*825#', description: 'Ouvrez le menu CAMTEL Blue.'),
      UssdCode(title: 'Consulter le solde', code: '*857#', description: 'Consultez votre solde CAMTEL Blue et vos offres.'),
      UssdCode(title: 'Consulter mon numéro', code: '*825*3*3#', description: 'Affichez votre numéro CAMTEL Blue.'),
      UssdCode(title: 'Blue Mo S (Spot)', code: '*825*1*1*2*1*1#', description: '1 Go valide 3h'),
      UssdCode(title: 'Blue Mo M (Cool)', code: '*825*1*1*2*1*2#', description: '1.5 Go valide 24h'),
      UssdCode(title: 'Blue Mo L (FAP)', code: '*825*1*1*2*1*3#', description: '3 Go valide 48h'),
      UssdCode(title: 'Blue Night', code: '*825*1*1*3*1#', description: '5 Go de 22h à 6h — 250 F'),
      UssdCode(title: 'Blue Night+', code: '*825*1*1*3*2#', description: '10 Go de 22h à 6h — 500 F'),
      UssdCode(title: 'Surf Day 200', code: '*825*1*1*1*1#', description: '350 Mo — 200 F / jour'),
      UssdCode(title: 'Surf Day 500', code: '*825*1*1*1*2#', description: '1.5 Go — 500 F / jour'),
      UssdCode(title: 'Surf Day 1000', code: '*825*1*1*1*3#', description: '3.5 Go — 1000 F / jour'),
      UssdCode(title: 'Blue One S', code: '*825*1*2*1#', description: '2 Go + 15 min appels — 1000 F / mois'),
      UssdCode(title: 'Blue One M', code: '*825*1*2*2#', description: '4.5 Go + 30 min appels — 3000 F / mois'),
      UssdCode(title: 'Blue One L', code: '*825*1*2*3#', description: '10 Go + 60 min appels — 5000 F / mois'),
      UssdCode(title: 'Blue One XL', code: '*825*1*2*4#', description: '25 Go + 120 min appels — 10000 F / mois'),
      UssdCode(title: 'Transfert de crédit', code: '*825*2#', description: 'Transférez du crédit vers un autre numéro Blue.'),
      UssdCode(title: 'Recharger du crédit', code: '*825*4#', description: 'Rechargez votre compte avec une carte.'),
    ];
  }
}

class UssdScreen extends StatefulWidget {
  const UssdScreen({super.key});

  @override
  State<UssdScreen> createState() => _UssdScreenState();
}

class _UssdScreenState extends State<UssdScreen> {
  String _searchQuery = '';

  List<UssdCode> get _filtered {
    if (_searchQuery.isEmpty) return UssdCode.all();
    return UssdCode.all().where((c) =>
        c.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.description.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  Future<void> _dialCode(String code) async {
    // Encode the USSD code for tel: URI
    // Replace # with %23 for proper USSD dialing
    final encoded = code.replaceAll('#', '%23');
    final uri = Uri.parse('tel:$encoded');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      // Fallback: copy to clipboard
      Clipboard.setData(ClipboardData(text: code));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$code copié dans le presse-papier'),
          backgroundColor: AppTheme.primaryColor,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$code copié !'),
        backgroundColor: AppTheme.primaryColor,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final codes = _filtered;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          autofocus: false,
          style: const TextStyle(color: AppTheme.textWhite, fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Rechercher des codes...',
            border: InputBorder.none,
            fillColor: Colors.transparent,
            filled: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: codes.length,
        separatorBuilder: (_, _) => const Divider(color: Colors.white10, height: 1),
        itemBuilder: (context, index) {
          final code = codes[index];
          return GestureDetector(
            onTap: () => _dialCode(code.code),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'blue',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          code.title,
                          style: const TextStyle(
                            color: AppTheme.textWhite,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              code.code,
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.phone, color: AppTheme.primaryColor, size: 16),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          code.description,
                          style: const TextStyle(
                            color: AppTheme.textGrey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppTheme.textGrey, size: 20),
                    onPressed: () => _copyCode(code.code),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
