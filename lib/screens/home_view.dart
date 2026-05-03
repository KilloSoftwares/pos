import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:pos/services/pos_provider.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _countController;
  late Animation<double> _pulseAnim;

  double _revenue = 0;
  int _txCount = 0;
  int _customers = 0;
  double _avgOrder = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _countController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _countController.addListener(() {
      final t = _countController.value;
      final transactions = ref.read(transactionsProvider);
      final customers = ref.read(customersProvider);
      
      final targetRevenue = transactions.fold(0.0, (sum, tx) => sum + tx.total);
      final targetTx = transactions.length;
      final targetCustomers = customers.length;
      final targetAvg = targetTx > 0 ? targetRevenue / targetTx : 0.0;

      setState(() {
        _revenue = targetRevenue * t;
        _txCount = (targetTx * t).round();
        _customers = (targetCustomers * t).round();
        _avgOrder = targetAvg * t;
      });
    });
    _countController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countController.dispose();
    super.dispose();
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    
    // Trigger count controller if new transactions arrive after initial load
    if (transactions.isNotEmpty && !_countController.isAnimating && _countController.isCompleted) {
        final targetRevenue = transactions.fold(0.0, (sum, tx) => sum + tx.total);
        if (_revenue < targetRevenue * 0.9) { // Avoid micro-updates triggering it
             _countController.forward(from: 0.8); 
        }
    }

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildLeft(transactions)),
          const SizedBox(width: 24),
          Expanded(flex: 1, child: _buildActivityFeed(transactions)),
        ],
      ),
    );
  }

  Widget _buildLeft(List<Transaction> transactions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _kpiCard('Revenue', '\$${_revenue.toStringAsFixed(2)}', '+15.4%', true, LucideIcons.dollarSign, const Color(0xFF00D2FF))),
            const SizedBox(width: 16),
            Expanded(child: _kpiCard('Transactions', '$_txCount', '+8.2%', true, LucideIcons.shoppingBag, const Color(0xFF6C63FF))),
            const SizedBox(width: 16),
            Expanded(child: _kpiCard('Customers', '$_customers', '+3.1%', true, LucideIcons.users, const Color(0xFFFF00D4))),
            const SizedBox(width: 16),
            Expanded(child: _kpiCard('Avg. Order', '\$${_avgOrder.toStringAsFixed(2)}', '-1.8%', false, LucideIcons.trendingUp, const Color(0xFFFFD700))),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(child: _buildRevenueChart(transactions)),
        const SizedBox(height: 24),
        _buildQuickActions(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Command Center', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 4),
            Text('${DateTime.now().toIso8601String().substring(0,10)} · Real-time Overview', style: const TextStyle(color: Colors.white38, fontSize: 14)),
          ],
        ),
        AnimatedBuilder(
          animation: _pulseAnim,
          builder: (ctx, _) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.1 * _pulseAnim.value),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6 * _pulseAnim.value)),
            ),
            child: Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: _pulseAnim.value), shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('LIVE', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 2)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, String trend, bool positive, IconData icon, Color color) {
    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(icon, size: 14, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(positive ? LucideIcons.trendingUp : LucideIcons.trendingDown, size: 12, color: positive ? Colors.greenAccent : Colors.redAccent),
              const SizedBox(width: 4),
              Text(trend, style: TextStyle(color: positive ? Colors.greenAccent : Colors.redAccent, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart(List<Transaction> transactions) {
    // Generate simple spark data from transactions
    final spots = transactions.isEmpty 
      ? [const FlSpot(0, 0)] 
      : List.generate(transactions.length, (i) {
          return FlSpot(i.toDouble(), transactions[transactions.length - 1 - i].total);
        });

    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Revenue Timeline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Row(children: [
                _chartLegend('Recent Orders', const Color(0xFF00D2FF)),
              ]),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => const FlLine(color: Colors.white10, strokeWidth: 1),
                ),
                titlesData: const FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: const Color(0xFF00D2FF),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [const Color(0xFF00D2FF).withValues(alpha: 0.3), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartLegend(String label, Color color) {
    return Row(children: [
      Container(width: 20, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12)),
    ]);
  }

  Widget _buildQuickActions() {
    final actions = [
      {'label': 'Void Last', 'icon': LucideIcons.undo2, 'color': const Color(0xFFFF6B6B)},
      {'label': 'Print Report', 'icon': LucideIcons.printer, 'color': const Color(0xFF00D2FF)},
      {'label': 'Cash Drawer', 'icon': LucideIcons.banknote, 'color': const Color(0xFFFFD700)},
      {'label': 'End Shift', 'icon': LucideIcons.logOut, 'color': const Color(0xFF6C63FF)},
    ];
    return Row(
      children: actions.map((a) {
        final color = a['color'] as Color;
        final icon = a['icon'] as IconData;
        final label = a['label'] as String;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$label action triggered')),
                );
              },
              child: GlassBox(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(width: 8),
                    Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActivityFeed(List<Transaction> transactions) {
    return GlassBox(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text('Live Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Text('Real-time event stream', style: TextStyle(fontSize: 12, color: Colors.white38)),
          ),
          const Divider(height: 1, color: Colors.white10),
          Expanded(
            child: transactions.isEmpty 
              ? const Center(child: Text('No activity yet', style: TextStyle(color: Colors.white12)))
              : ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, i) {
                  final tx = transactions[i];
                  final color = const Color(0xFF00D2FF);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10))),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
                          child: Icon(LucideIcons.shoppingBag, size: 14, color: color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Order ${tx.id} completed', style: const TextStyle(fontSize: 12, color: Color(0xDEFFFFFF)), maxLines: 2),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_timeAgo(tx.timestamp), style: const TextStyle(fontSize: 10, color: Colors.white38)),
                                  Text('+\$${tx.total.toStringAsFixed(2)}', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white10))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.arrowDown, size: 14, color: Colors.white38),
                const SizedBox(width: 6),
                Text('${transactions.length} events today', style: const TextStyle(fontSize: 12, color: Colors.white38)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
