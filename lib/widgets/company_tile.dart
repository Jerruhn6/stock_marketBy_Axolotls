import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/company.dart';
import '../providers/market_provider.dart';

class CompanyTile extends StatelessWidget {
  final Company company;

  const CompanyTile({super.key, required this.company});

  @override
  Widget build(BuildContext context) {
    final bool isUp = company.change >= 0;
    final color = isUp ? Colors.greenAccent : Colors.redAccent;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    company.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        isUp ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                        color: color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isUp ? '+' : ''}${company.change.toStringAsFixed(2)} (${company.percentChange.toStringAsFixed(2)}%)',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${company.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ActionButton(
                      label: 'BUY',
                      color: Colors.blueAccent,
                      onPressed: () => _showTransactionDialog(context, true),
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      label: 'SELL',
                      color: Colors.orangeAccent,
                      onPressed: () => _showTransactionDialog(context, false),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDialog(BuildContext context, bool isBuy) {
    final provider = Provider.of<MarketProvider>(context, listen: false);
    final controller = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${isBuy ? 'Buy' : 'Sell'} ${company.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Current Price: ₹${company.price.toStringAsFixed(2)}'),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of Shares',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = int.tryParse(controller.text) ?? 0;
                if (amount <= 0) return;

                if (isBuy) {
                  final totalCost = company.price * amount;
                  if (provider.balance >= totalCost) {
                    provider.buyShares(company, amount);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Bought $amount shares of ${company.name}')),
                    );
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Insufficient balance!'), backgroundColor: Colors.redAccent),
                    );
                  }
                } else {
                  final portfolioIndex = provider.portfolio.indexWhere((item) => item.companyName == company.name);
                  if (portfolioIndex != -1 && provider.portfolio[portfolioIndex].shares >= amount) {
                    provider.sellShares(company, amount);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Sold $amount shares of ${company.name}')),
                    );
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Not enough shares to sell!'), backgroundColor: Colors.redAccent),
                    );
                  }
                }
              },
              child: Text(isBuy ? 'BUY' : 'SELL'),
            ),
          ],
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          side: BorderSide(color: color.withOpacity(0.5)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }
}
