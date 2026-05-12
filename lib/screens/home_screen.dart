import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../widgets/transaction_card.dart';
import 'main_screen.dart';
import 'ussd_screen.dart';
import 'receipt_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool showHeader;
  final String? title;

  const HomeScreen({super.key, this.showHeader = true, this.title});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Transaction> _recentTransactions = [];
  bool _loadingTransactions = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final data = await ApiService.getHistory();
      if (!mounted) return;
      setState(() {
        _recentTransactions = data
            .map<Transaction>((e) => Transaction.fromJson(e))
            .take(3)
            .toList();
        _loadingTransactions = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingTransactions = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final recentTransactions = _recentTransactions;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MunaPay',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Recharge Blue rapide',
                        style: TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_outline, color: AppTheme.textWhite, size: 24),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Two main buttons
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.phone_android,
                      iconColor: AppTheme.primaryColor,
                      label: 'Acheter du crédit',
                      onTap: () {
                        final mainState = context.findAncestorStateOfType<MainScreenState>();
                        mainState?.switchTab(1);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.wifi,
                      iconColor: AppTheme.secondaryColor,
                      label: 'Achetez un forfait',
                      onTap: () {
                        final mainState = context.findAncestorStateOfType<MainScreenState>();
                        mainState?.switchTab(2);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Actions rapides
              const Text(
                'Actions rapides',
                style: TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.phone_in_talk,
                      iconColor: AppTheme.primaryColor,
                      label: 'Codes USSD',
                      onTap: () {
                        Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const UssdScreen()));
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.local_offer,
                      iconColor: AppTheme.orangeMoney,
                      label: 'Bons plans',
                      onTap: () {
                        final mainState = context.findAncestorStateOfType<MainScreenState>();
                        mainState?.switchTab(2);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.swap_horiz,
                      iconColor: const Color(0xFF7C4DFF),
                      label: 'Convertir crédit en forfait',
                      onTap: () {
                        final mainState = context.findAncestorStateOfType<MainScreenState>();
                        mainState?.switchTab(2);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.headset_mic,
                      iconColor: AppTheme.secondaryColor,
                      label: 'Obtenir une assistance',
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: AppTheme.cardDark,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (_) => Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 40,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Icon(Icons.headset_mic, color: AppTheme.primaryColor, size: 48),
                                const SizedBox(height: 16),
                                const Text(
                                  'Besoin d\'aide ?',
                                  style: TextStyle(
                                    color: AppTheme.textWhite,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Contactez-nous par WhatsApp ou appelez le service client Blue.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                                ),
                                const SizedBox(height: 20),
                                _ContactTile(icon: Icons.phone, label: 'Appeler Blue', value: '8200'),
                                const SizedBox(height: 10),
                                _ContactTile(icon: Icons.chat, label: 'WhatsApp MunaPay', value: '+237 6XX XXX XXX'),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Transactions récentes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Transactions récentes',
                    style: TextStyle(
                      color: AppTheme.textWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: _loadTransactions,
                    child: const Icon(Icons.refresh, color: AppTheme.primaryColor, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (_loadingTransactions)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
                )
              else if (recentTransactions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long, size: 56, color: AppTheme.textGrey.withValues(alpha: 0.4)),
                      const SizedBox(height: 12),
                      const Text(
                        'Aucune transaction récente',
                        style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
                      ),
                    ],
                  ),
                )
              else
                ...recentTransactions.map((t) => TransactionCard(
                      transaction: t,
                      onTap: () {
                        Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ReceiptScreen(transaction: t)));
                      },
                    )),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.darkBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppTheme.textWhite, fontSize: 14, fontWeight: FontWeight.w600)),
              Text(value, style: const TextStyle(color: AppTheme.textGrey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
