import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';

class WalletView extends StatefulWidget {
  const WalletView({super.key});

  @override
  State<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<WalletView> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnim;
  late Timer _priceTimer;

  double _btcPrice = 67420.50;
  double _ethPrice = 3218.75;
  double _solPrice = 148.32;
  final double _todayRevenue = 12450.75;

  final List<Map<String, dynamic>> _settlements = [
    {'id': 'STL-001', 'fiat': '\$4,250.00', 'crypto': '0.0630 BTC', 'asset': 'BTC', 'time': '2h ago', 'status': 'Confirmed', 'txHash': '0x3f2a...b81c'},
    {'id': 'STL-002', 'fiat': '\$2,180.50', 'crypto': '0.6780 ETH', 'asset': 'ETH', 'time': '5h ago', 'status': 'Confirmed', 'txHash': '0x7d1e...c45a'},
    {'id': 'STL-003', 'fiat': '\$3,890.00', 'crypto': '26.23 SOL', 'asset': 'SOL', 'time': '8h ago', 'status': 'Pending', 'txHash': '0x9b4f...e22d'},
    {'id': 'STL-004', 'fiat': '\$2,130.25', 'crypto': '0.0316 BTC', 'asset': 'BTC', 'time': '1d ago', 'status': 'Confirmed', 'txHash': '0x1c8a...f90b'},
  ];

  final List<Map<String, dynamic>> _portfolio = [];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));

    // Simulate live price ticks
    _priceTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        setState(() {
          _btcPrice += (Random().nextDouble() - 0.5) * 80;
          _ethPrice += (Random().nextDouble() - 0.5) * 15;
          _solPrice += (Random().nextDouble() - 0.5) * 2;
        });
      }
    });

    _buildPortfolio();
  }

  void _buildPortfolio() {
    _portfolio.addAll([
      {'asset': 'Bitcoin', 'symbol': 'BTC', 'amount': 0.1846, 'price': _btcPrice, 'change24h': 2.4, 'color': const Color(0xFFF7931A)},
      {'asset': 'Ethereum', 'symbol': 'ETH', 'amount': 3.854, 'price': _ethPrice, 'change24h': -0.8, 'color': const Color(0xFF627EEA)},
      {'asset': 'Solana', 'symbol': 'SOL', 'amount': 84.2, 'price': _solPrice, 'change24h': 5.2, 'color': const Color(0xFF9945FF)},
    ]);
  }

  @override
  void dispose() {
    _glowController.dispose();
    _priceTimer.cancel();
    super.dispose();
  }

  double get _portfolioUSD => _btcPrice * 0.1846 + _ethPrice * 3.854 + _solPrice * 84.2;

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
        Text('Crypto Wallet', style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: 4),
        const Text('Live settlement & portfolio tracker', style: TextStyle(color: Colors.white38, fontSize: 14)),
        const SizedBox(height: 24),
        _buildMainCard(),
        const SizedBox(height: 20),
        _buildPortfolioCards(),
        const SizedBox(height: 20),
        Expanded(child: _buildSettlements()),
      ],
    );
  }

  Widget _buildMainCard() {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (ctx, _) => Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D47A1), Color(0xFF1A237E), Color(0xFF311B92)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF00D2FF).withValues(alpha: 0.3 * _glowAnim.value)),
          boxShadow: [BoxShadow(color: const Color(0xFF00D2FF).withValues(alpha: 0.15 * _glowAnim.value), blurRadius: 30, spreadRadius: 5)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total Portfolio Value', style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 8),
                Text('\$${_portfolioUSD.toStringAsFixed(2)}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -1)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(LucideIcons.trendingUp, size: 14, color: Colors.greenAccent),
                  const SizedBox(width: 4),
                  const Text('+\$890.24 today', style: TextStyle(color: Colors.greenAccent, fontSize: 12)),
                ]),
              ]),
              Column(children: [
                const Icon(LucideIcons.bitcoin, color: Color(0xFFF7931A), size: 40),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                  child: const Text('Active', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ]),
            ]),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: _cardStat('Today\'s Revenue', '\$${_todayRevenue.toStringAsFixed(2)}', const Color(0xFF00D2FF))),
              const SizedBox(width: 20),
              Expanded(child: _cardStat('Settled', '\$9,230.50', Colors.greenAccent)),
              const SizedBox(width: 20),
              Expanded(child: _cardStat('Pending', '\$3,220.25', const Color(0xFFFFD700))),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _cardStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
      ]),
    );
  }

  Widget _buildPortfolioCards() {
    return Row(
      children: _portfolio.map((asset) {
        final color = asset['color'] as Color;
        final change = asset['change24h'] as double;
        final positive = change >= 0;
        final livePrice = asset['symbol'] == 'BTC' ? _btcPrice : asset['symbol'] == 'ETH' ? _ethPrice : _solPrice;
        final value = livePrice * (asset['amount'] as double);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GlassBox(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(asset['symbol'] as String, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: positive ? Colors.greenAccent.withValues(alpha: 0.1) : Colors.redAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text('${positive ? '+' : ''}${change.toStringAsFixed(1)}%', style: TextStyle(color: positive ? Colors.greenAccent : Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ]),
                const SizedBox(height: 8),
                Text('\$${livePrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${(asset['amount'] as double).toStringAsFixed(4)} ${asset['symbol']}', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 8),
                Text('\$${value.toStringAsFixed(2)}', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
              ]),
            ),
          ),
        );
      }).toList()..last,
    );
  }

  Widget _buildSettlements() {
    return GlassBox(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text('Settlement History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text('Fiat → Crypto conversions', style: TextStyle(fontSize: 11, color: Colors.white38)),
          ),
          const Divider(height: 1, color: Colors.white10),
          Expanded(
            child: ListView.builder(
              itemCount: _settlements.length,
              itemBuilder: (_, i) {
                final s = _settlements[i];
                final isConfirmed = s['status'] == 'Confirmed';
                final color = isConfirmed ? Colors.greenAccent : const Color(0xFFFFD700);
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10))),
                  child: Row(children: [
                    Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s['id'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(s['txHash'] as String, style: const TextStyle(color: Colors.white24, fontSize: 10, fontFamily: 'monospace')),
                    ])),
                    Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s['fiat'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('→ ${s['crypto']}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    ])),
                    Expanded(flex: 1, child: Text(s['time'] as String, style: const TextStyle(color: Colors.white38, fontSize: 12))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.4))),
                      child: Text(s['status'] as String, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRight() {
    return Column(
      children: [
        GlassBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(LucideIcons.zap, color: Color(0xFF00D2FF), size: 16),
                SizedBox(width: 8),
                Text('Live Prices', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 4),
              const Text('Updates every 3s', style: TextStyle(fontSize: 10, color: Colors.white38)),
              const SizedBox(height: 20),
              _priceRow('BTC', _btcPrice, const Color(0xFFF7931A)),
              const SizedBox(height: 14),
              _priceRow('ETH', _ethPrice, const Color(0xFF627EEA)),
              const SizedBox(height: 14),
              _priceRow('SOL', _solPrice, const Color(0xFF9945FF)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GlassBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Wallet Address', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Settlement destination', style: TextStyle(fontSize: 11, color: Colors.white38)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
                child: const Text('0x3f2a8b...c81d', style: TextStyle(fontFamily: 'monospace', color: Color(0xFF00D2FF), fontSize: 13)),
              ),
              const SizedBox(height: 16),
              const _QRWidget(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GlassBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quick Convert', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _convertBtn('USD→BTC', const Color(0xFFF7931A))),
                const SizedBox(width: 10),
                Expanded(child: _convertBtn('USD→ETH', const Color(0xFF627EEA))),
              ]),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: _convertBtn('Settle All Now', Colors.greenAccent)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _priceRow(String symbol, double price, Color color) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(symbol, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      Text('\$${price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    ]);
  }

  Widget _convertBtn(String label, Color color) {
    return ElevatedButton(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label process initiated')),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.15),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color.withValues(alpha: 0.4))),
        elevation: 0,
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _QRWidget extends StatelessWidget {
  const _QRWidget();

  @override
  Widget build(BuildContext context) {
    // Simulated QR code using a grid pattern
    return Center(
      child: Container(
        width: 100,
        height: 100,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: CustomPaint(painter: _QRPainter()),
      ),
    );
  }
}

class _QRPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final rng = Random(42);
    final cell = size.width / 11;
    // Corner squares
    for (final pos in [(0, 0), (7, 0), (0, 7)]) {
      canvas.drawRect(Rect.fromLTWH(pos.$1 * cell, pos.$2 * cell, cell * 3, cell * 3), paint);
      canvas.drawRect(Rect.fromLTWH(pos.$1 * cell + cell * 0.5, pos.$2 * cell + cell * 0.5, cell * 2, cell * 2), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH(pos.$1 * cell + cell, pos.$2 * cell + cell, cell, cell), paint);
    }
    // Random data cells
    for (int row = 0; row < 11; row++) {
      for (int col = 0; col < 11; col++) {
        if (row < 3 && (col < 3 || col >= 7)) continue;
        if (row >= 7 && col < 3) continue;
        if (rng.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(col * cell + 1, row * cell + 1, cell - 2, cell - 2), paint);
        }
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
