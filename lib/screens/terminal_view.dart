import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:pos/services/payment_service.dart';
import 'package:pos/services/pos_provider.dart';

class TerminalView extends ConsumerStatefulWidget {
  const TerminalView({super.key});

  @override
  ConsumerState<TerminalView> createState() => _TerminalViewState();
}

class _TerminalViewState extends ConsumerState<TerminalView> {
  final PaymentService _paymentService = PaymentService();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: _buildProductGrid()),
          const SizedBox(width: 30),
          Expanded(flex: 1, child: _buildCartSummary()),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    final products = ref.watch(productsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Terminal', style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: 20),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.2,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _productCard(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _productCard(Product product) {
    return GestureDetector(
      onTap: () => ref.read(cartProvider.notifier).add(product),
      child: GlassBox(
        opacity: 0.05,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(product.icon, size: 40, color: Colors.cyan),
            const SizedBox(height: 15),
            Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text('\$${product.price.toStringAsFixed(2)}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }

  Widget _buildCartSummary() {
    final cartItems = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).total;

    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Current Order', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              if (cartItems.isNotEmpty)
                IconButton(
                  icon: const Icon(LucideIcons.trash2, color: Colors.redAccent, size: 20),
                  onPressed: () => ref.read(cartProvider.notifier).clear(),
                ),
            ],
          ),
          const Divider(height: 40, color: Colors.white24),
          Expanded(
            child: cartItems.isEmpty
                ? const Center(child: Text('Cart is empty', style: TextStyle(color: Colors.white30)))
                : ListView.builder(
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name),
                                  Text(
                                    '${item.quantity}x \$${item.product.price}',
                                    style: const TextStyle(fontSize: 12, color: Colors.white54),
                                  ),
                                ],
                              ),
                            ),
                            Text('\$${item.total.toStringAsFixed(2)}'),
                            IconButton(
                              icon: const Icon(LucideIcons.x, size: 16, color: Colors.white30),
                              onPressed: () => ref.read(cartProvider.notifier).remove(item.product.id),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 40, color: Colors.white24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 18)),
              Text('\$${total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.cyan)),
            ],
          ),
          const SizedBox(height: 30),
          _paymentButton('Tap to Pay (NFC)', Icons.contactless, Colors.cyan, () => _showNFCPayment(total)),
          const SizedBox(height: 15),
          _paymentButton('Generate Link', LucideIcons.link, Colors.purpleAccent, () => _showLinkPayment(total)),
        ],
      ),
    );
  }

  Widget _paymentButton(String label, IconData icon, Color color, VoidCallback onTap) {
    final cartItems = ref.watch(cartProvider);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: cartItems.isNotEmpty ? onTap : null,
        icon: Icon(icon, color: Colors.white),
        label: Text(label, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.2),
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: color.withValues(alpha: 0.5)),
          ),
        ),
      ),
    );
  }

  void _showNFCPayment(double total) {
    showDialog(
      context: context,
      builder: (context) => _NFCPaymentModal(total: total, service: _paymentService, onComplete: () {
        ref.read(posServiceProvider).completePurchase();
      }),
    );
  }

  void _showLinkPayment(double total) {
    showDialog(
      context: context,
      builder: (context) => _LinkPaymentModal(total: total, service: _paymentService),
    );
  }
}

class _LinkPaymentModal extends StatefulWidget {
  final double total;
  final PaymentService service;

  const _LinkPaymentModal({required this.total, required this.service});

  @override
  State<_LinkPaymentModal> createState() => _LinkPaymentModalState();
}

class _LinkPaymentModalState extends State<_LinkPaymentModal> {
  bool _generating = false;
  String? _link;

  void _generate() async {
    setState(() => _generating = true);
    final link = await widget.service.generatePaymentLink(widget.total);
    if (mounted) {
      setState(() {
        _generating = false;
        _link = link;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _generate();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassBox(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_generating) ...[
              const CircularProgressIndicator(color: Colors.purpleAccent),
              const SizedBox(height: 30),
              const Text('Generating Secure Link...', style: TextStyle(fontSize: 18)),
            ] else if (_link != null) ...[
              const Icon(LucideIcons.link, color: Colors.purpleAccent, size: 60),
              const SizedBox(height: 20),
              const Text('Virtual Payment Link', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              SelectableText(_link!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.cyan)),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NFCPaymentModal extends StatefulWidget {
  final double total;
  final PaymentService service;
  final VoidCallback onComplete;

  const _NFCPaymentModal({required this.total, required this.service, required this.onComplete});

  @override
  State<_NFCPaymentModal> createState() => _NFCPaymentModalState();
}

class _NFCPaymentModalState extends State<_NFCPaymentModal> {
  bool _processing = false;
  PaymentStatus? _status;

  void _startPayment() async {
    setState(() {
      _processing = true;
    });
    final result = await widget.service.processProductionPayment(
      amount: widget.total,
      currency: 'usd',
      convertToCrypto: true,
    );
    if (mounted) {
      setState(() {
        _processing = false;
        _status = result['status'] as PaymentStatus;
      });
      if (_status == PaymentStatus.success) {
        widget.onComplete();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _startPayment();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassBox(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_processing) ...[
              const CircularProgressIndicator(color: Colors.cyan),
              const SizedBox(height: 30),
              const Text('Hold Card Near Terminal', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              Text('Processing \$${widget.total}', style: const TextStyle(color: Colors.white54)),
            ] else if (_status == PaymentStatus.success) ...[
              const Icon(LucideIcons.checkCircle2, color: Colors.greenAccent, size: 80),
              const SizedBox(height: 20),
              const Text('Payment Successful!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ] else ...[
              const Icon(LucideIcons.xCircle, color: Colors.redAccent, size: 80),
              const SizedBox(height: 20),
              const Text('Payment Failed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
