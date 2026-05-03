import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';

class InsightsView extends StatefulWidget {
  const InsightsView({super.key});

  @override
  State<InsightsView> createState() => _InsightsViewState();
}

class _InsightsViewState extends State<InsightsView> with SingleTickerProviderStateMixin {
  late AnimationController _barController;
  late Animation<double> _barAnim;

  // Heatmap: 7 days × 12 hours (8am–8pm)
  final List<List<double>> _heatmap = List.generate(7, (day) {
    return List.generate(12, (hour) {
      // Simulate realistic sales patterns: lunch peaks, weekend boosts
      final base = (day >= 5 ? 1.4 : 1.0);
      final hourPeak = (hour >= 3 && hour <= 5) ? 2.0 : (hour >= 7 && hour <= 9 ? 1.6 : 0.6);
      return (base * hourPeak * (0.5 + Random(day * 12 + hour).nextDouble())).clamp(0.0, 3.0);
    });
  });

  final List<Map<String, dynamic>> _topProducts = [
    {'name': 'Quantum Coffee', 'sales': 234, 'revenue': 2808.0, 'icon': LucideIcons.coffee},
    {'name': 'Neon Burger', 'sales': 189, 'revenue': 4725.0, 'icon': LucideIcons.utensils},
    {'name': 'Cyber Tea', 'sales': 156, 'revenue': 1248.0, 'icon': LucideIcons.cupSoda},
    {'name': 'Fusion Drink', 'sales': 142, 'revenue': 2130.0, 'icon': LucideIcons.zap},
    {'name': 'Nano Cake', 'sales': 121, 'revenue': 2178.0, 'icon': LucideIcons.cake},
  ];

  final List<Map<String, dynamic>> _aiInsights = [
    {'icon': LucideIcons.trendingUp, 'color': Color(0xFF00D2FF), 'title': 'Peak Hour Incoming', 'body': 'Based on patterns, expect a 40% sales spike at 12:30 PM. Consider staffing up.'},
    {'icon': LucideIcons.alertTriangle, 'color': Color(0xFFFFD700), 'title': 'Restock Alert', 'body': 'Data Fries will sell out in ~2 hours at current velocity. Reorder threshold reached.'},
    {'icon': LucideIcons.star, 'color': Color(0xFFFF00D4), 'title': 'Top Performer', 'body': 'Quantum Coffee drives 22.6% of daily revenue. Promote it in combo deals for +15% uplift.'},
    {'icon': LucideIcons.users, 'color': Color(0xFF6C63FF), 'title': 'Customer Insight', 'body': '68% of today\'s sales are returning customers. Loyalty program engagement is at an all-time high.'},
  ];

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _barAnim = CurvedAnimation(parent: _barController, curve: Curves.easeOutCubic);
    _barController.forward();
  }

  @override
  void dispose() {
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: _buildLeft()),
          const SizedBox(width: 24),
          Expanded(flex: 1, child: _buildRight()),
        ],
      ),
    );
  }

  Widget _buildLeft() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('AI Insights', style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: 4),
        const Text('Powered by predictive analytics engine', style: TextStyle(color: Colors.white38, fontSize: 14)),
        const SizedBox(height: 24),
        Column(
          children: _aiInsights.map((insight) {
            final color = insight['color'] as Color;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GlassBox(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(15)),
                      child: Icon(insight['icon'] as IconData, color: color, size: 22),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(insight['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                                child: Text('AI', style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(insight['body'] as String, style: const TextStyle(color: Colors.white54, fontSize: 12, height: 1.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildHeatmap()),
      ],
    );
  }

  Widget _buildHeatmap() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const hours = ['8a', '9a', '10a', '11a', '12p', '1p', '2p', '3p', '4p', '5p', '6p', '7p'];
    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sales Heatmap', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Busiest hours across the week', style: TextStyle(fontSize: 11, color: Colors.white38)),
          const SizedBox(height: 16),
          Row(
            children: [
              const SizedBox(width: 28),
              ...hours.map((h) => Expanded(child: Text(h, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9, color: Colors.white38)))),
            ],
          ),
          const SizedBox(height: 6),
          ...List.generate(7, (day) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text(days[day], style: const TextStyle(fontSize: 10, color: Colors.white38))),
                  ...List.generate(12, (hour) {
                    final val = _heatmap[day][hour];
                    final alpha = (val / 3.0).clamp(0.0, 1.0);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: AspectRatio(
                          aspectRatio: 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Color.lerp(const Color(0xFF6C63FF).withValues(alpha: 0.05), const Color(0xFF00D2FF), alpha),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Low', style: TextStyle(fontSize: 10, color: Colors.white38)),
              const SizedBox(width: 8),
              ...List.generate(5, (i) {
                final alpha = i / 4;
                return Expanded(
                  child: Container(
                    height: 6,
                    color: Color.lerp(const Color(0xFF6C63FF).withValues(alpha: 0.1), const Color(0xFF00D2FF), alpha),
                  ),
                );
              }),
              const SizedBox(width: 8),
              const Text('High', style: TextStyle(fontSize: 10, color: Colors.white38)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRight() {
    final maxSales = _topProducts.map((p) => p['sales'] as int).reduce((a, b) => a > b ? a : b).toDouble();
    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Text('By units sold today', style: TextStyle(fontSize: 11, color: Colors.white38)),
          const SizedBox(height: 20),
          Expanded(
            child: AnimatedBuilder(
              animation: _barAnim,
              builder: (ctx, _) {
                return Column(
                  children: _topProducts.asMap().entries.map((e) {
                    final i = e.key;
                    final p = e.value;
                    final frac = (p['sales'] as int) / maxSales * _barAnim.value;
                    final colors = [const Color(0xFF00D2FF), const Color(0xFF6C63FF), const Color(0xFFFF00D4), const Color(0xFFFFD700), const Color(0xFF00FF88)];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(p['icon'] as IconData, size: 14, color: colors[i]),
                              const SizedBox(width: 6),
                              Expanded(child: Text(p['name'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                              Text('${p['sales']}', style: TextStyle(fontSize: 12, color: colors[i], fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: frac,
                              backgroundColor: colors[i].withValues(alpha: 0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(colors[i]),
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('\$${(p['revenue'] as double).toStringAsFixed(0)} revenue', style: const TextStyle(fontSize: 10, color: Colors.white38)),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const Divider(color: Colors.white10),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _miniStat('Forecast', '\$14,200', const Color(0xFF00D2FF)),
              _miniStat('Margin', '34.2%', const Color(0xFF00FF88)),
              _miniStat('Returns', '0.3%', const Color(0xFFFF6B6B)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white38)),
      ],
    );
  }
}
