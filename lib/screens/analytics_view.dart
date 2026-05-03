import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/services/pos_provider.dart';

class AnalyticsView extends ConsumerWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    
    final totalRevenue = transactions.fold(0.0, (sum, tx) => sum + tx.total);
    final txCount = transactions.length;
    final avgOrder = txCount > 0 ? totalRevenue / txCount : 0.0;

    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Analytics', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(child: _statCard('Revenue', '\$${totalRevenue.toStringAsFixed(2)}', '+15%', LucideIcons.dollarSign)),
                const SizedBox(width: 20),
                Expanded(child: _statCard('Transactions', '$txCount', '+8%', LucideIcons.shoppingBag)),
                const SizedBox(width: 20),
                Expanded(child: _statCard('Avg. Order', '\$${avgOrder.toStringAsFixed(2)}', '-2%', LucideIcons.trendingUp)),
              ],
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 300,
              child: GlassBox(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Revenue Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 40),
                      Expanded(child: _buildChart(transactions)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text('Recent Transactions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _transactionList(transactions),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, String trend, IconData icon) {
    bool isPositive = trend.startsWith('+');
    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54)),
              Icon(icon, size: 16, color: Colors.cyan),
            ],
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(trend, style: TextStyle(color: isPositive ? Colors.greenAccent : Colors.redAccent, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildChart(List<Transaction> transactions) {
    final spots = transactions.isEmpty 
      ? [const FlSpot(0, 0)] 
      : List.generate(transactions.length, (i) {
          return FlSpot(i.toDouble(), transactions[transactions.length - 1 - i].total);
        });

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.cyan,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.cyan.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _transactionList(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return const GlassBox(
        child: Center(child: Padding(
          padding: EdgeInsets.all(40.0),
          child: Text('No transactions recorded yet', style: TextStyle(color: Colors.white24)),
        )),
      );
    }

    return GlassBox(
      padding: EdgeInsets.zero,
      child: Column(
        children: transactions.take(10).map((tx) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.id, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${tx.timestamp.hour}:${tx.timestamp.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 12, color: Colors.white38)),
                  ],
                ),
                Row(
                  children: [
                    Text('\$${tx.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyan)),
                    const SizedBox(width: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'Success',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
