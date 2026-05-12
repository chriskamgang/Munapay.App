import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';
import '../widgets/transaction_card.dart';
import 'receipt_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Transaction> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getHistory();
      setState(() {
        _transactions = data.map<Transaction>((e) => Transaction.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
          : _transactions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long, size: 64, color: AppTheme.textGrey.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      const Text('Aucune transaction', style: TextStyle(color: AppTheme.textGrey, fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppTheme.primaryColor,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _transactions.length,
                    itemBuilder: (context, index) {
                      return TransactionCard(
                        transaction: _transactions[index],
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => ReceiptScreen(transaction: _transactions[index]),
                          ));
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
