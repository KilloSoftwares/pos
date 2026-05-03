import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:pos/services/pos_provider.dart';

class CustomersView extends ConsumerStatefulWidget {
  const CustomersView({super.key});

  @override
  ConsumerState<CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends ConsumerState<CustomersView> with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Customer? _selectedCustomer;
  late AnimationController _detailController;
  late Animation<double> _detailAnim;

  @override
  void initState() {
    super.initState();
    _detailController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _detailAnim = CurvedAnimation(parent: _detailController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  Color _tierColor(LoyaltyTier tier) {
    switch (tier) {
      case LoyaltyTier.platinum: return const Color(0xFF00D2FF);
      case LoyaltyTier.gold: return const Color(0xFFFFD700);
      case LoyaltyTier.silver: return const Color(0xFFB0BEC5);
      case LoyaltyTier.bronze: return const Color(0xFFCD7F32);
    }
  }

  String _tierLabel(LoyaltyTier tier) => tier.name[0].toUpperCase() + tier.name.substring(1);

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  String _initials(String name) {
    final parts = name.split(' ');
    return parts.length >= 2 ? '${parts[0][0]}${parts[1][0]}' : name[0];
  }

  void _selectCustomer(Customer c) {
    setState(() => _selectedCustomer = c);
    _detailController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    final filtered = customers.where((c) {
      final q = _searchQuery.toLowerCase();
      return c.name.toLowerCase().contains(q) || c.email.toLowerCase().contains(q) || c.id.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Row(
        children: [
          Expanded(flex: 3, child: _buildList(customers, filtered)),
          if (_selectedCustomer != null) ...[
            const SizedBox(width: 24),
            SizedBox(width: 320, child: _buildDetail(_selectedCustomer!)),
          ],
        ],
      ),
    );
  }

  Widget _buildList(List<Customer> allCustomers, List<Customer> filtered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Customers', style: Theme.of(context).textTheme.displayLarge),
            Row(children: [
              _statPill('${allCustomers.length} Total', LucideIcons.users, const Color(0xFF00D2FF)),
              const SizedBox(width: 12),
              _statPill('${allCustomers.where((c) => c.tier == LoyaltyTier.gold || c.tier == LoyaltyTier.platinum).length} VIP', LucideIcons.star, const Color(0xFFFFD700)),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => _AddCustomerDialog(
                      onSave: (name, email) {
                        final newCustomer = Customer(
                          id: 'C${(allCustomers.length + 1).toString().padLeft(3, '0')}',
                          name: name,
                          email: email,
                          tier: LoyaltyTier.bronze,
                          totalSpend: 0,
                          visits: 0,
                          points: 0,
                          lastVisit: DateTime.now(),
                        );
                        ref.read(customersProvider.notifier).addCustomer(newCustomer);
                      },
                    ),
                  );
                },
                icon: const Icon(LucideIcons.userPlus, size: 16, color: Colors.white),
                label: const Text('Add Customer', style: TextStyle(color: Colors.white, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFF6C63FF))),
                ),
              ),
            ]),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search by name, email or ID...',
            hintStyle: const TextStyle(color: Colors.white24),
            prefixIcon: const Icon(LucideIcons.search, size: 18, color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF00D2FF))),
          ),
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: GlassBox(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _tableHeader(),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => _customerRow(filtered[i]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10))),
      child: const Row(children: [
        SizedBox(width: 44),
        Expanded(flex: 3, child: Text('Customer', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(flex: 2, child: Text('Tier', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(flex: 2, child: Text('Spend', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(flex: 1, child: Text('Visits', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(flex: 2, child: Text('Points', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(flex: 2, child: Text('Last Visit', style: TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600))),
        SizedBox(width: 40),
      ]),
    );
  }

  Widget _customerRow(Customer c) {
    final isSelected = _selectedCustomer?.id == c.id;
    final tierColor = _tierColor(c.tier);
    return GestureDetector(
      onTap: () => _selectCustomer(c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00D2FF).withValues(alpha: 0.05) : Colors.transparent,
          border: Border(
            left: BorderSide(color: isSelected ? const Color(0xFF00D2FF) : Colors.transparent, width: 3),
            bottom: const BorderSide(color: Colors.white10),
          ),
        ),
        child: Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: tierColor.withValues(alpha: 0.2), shape: BoxShape.circle, border: Border.all(color: tierColor.withValues(alpha: 0.5))),
            child: Center(child: Text(_initials(c.name), style: TextStyle(color: tierColor, fontWeight: FontWeight.bold, fontSize: 12))),
          ),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(c.email, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ])),
          Expanded(flex: 2, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: tierColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
            child: Text(_tierLabel(c.tier), style: TextStyle(color: tierColor, fontSize: 11, fontWeight: FontWeight.bold)),
          )),
          Expanded(flex: 2, child: Text('\$${c.totalSpend.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Expanded(flex: 1, child: Text('${c.visits}', style: const TextStyle(color: Colors.white70, fontSize: 13))),
          Expanded(flex: 2, child: Row(children: [
            const Icon(LucideIcons.star, size: 12, color: Color(0xFFFFD700)),
            const SizedBox(width: 4),
            Text('${c.points}', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 13, fontWeight: FontWeight.w600)),
          ])),
          Expanded(flex: 2, child: Text(_timeAgo(c.lastVisit), style: const TextStyle(color: Colors.white38, fontSize: 12))),
          IconButton(icon: const Icon(LucideIcons.chevronRight, size: 16, color: Colors.white30), onPressed: () => _selectCustomer(c)),
        ]),
      ),
    );
  }

  Widget _buildDetail(Customer c) {
    final tierColor = _tierColor(c.tier);
    final nextTierPoints = c.tier == LoyaltyTier.platinum ? c.points : (c.tier == LoyaltyTier.gold ? 10000 : c.tier == LoyaltyTier.silver ? 5000 : 2000);
    final progress = (c.points / nextTierPoints).clamp(0.0, 1.0);

    return FadeTransition(
      opacity: _detailAnim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.1, 0), end: Offset.zero).animate(_detailAnim),
        child: GlassBox(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [tierColor.withValues(alpha: 0.15), Colors.transparent]),
                  border: const Border(bottom: BorderSide(color: Colors.white10)),
                ),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Customer Profile', style: TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(LucideIcons.x, size: 16, color: Colors.white38), onPressed: () { setState(() => _selectedCustomer = null); _detailController.reverse(); }),
                  ]),
                  const SizedBox(height: 16),
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(color: tierColor.withValues(alpha: 0.2), shape: BoxShape.circle, border: Border.all(color: tierColor, width: 2)),
                    child: Center(child: Text(_initials(c.name), style: TextStyle(color: tierColor, fontWeight: FontWeight.bold, fontSize: 22))),
                  ),
                  const SizedBox(height: 12),
                  Text(c.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(c.email, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: tierColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: tierColor.withValues(alpha: 0.5))),
                    child: Text('${_tierLabel(c.tier)} Member · ${c.id}', style: TextStyle(color: tierColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _detailRow(LucideIcons.dollarSign, 'Total Spend', '\$${c.totalSpend.toStringAsFixed(2)}', const Color(0xFF00D2FF)),
                    const SizedBox(height: 12),
                    _detailRow(LucideIcons.shoppingBag, 'Total Visits', '${c.visits} visits', const Color(0xFF6C63FF)),
                    const SizedBox(height: 12),
                    _detailRow(LucideIcons.clock, 'Last Seen', _timeAgo(c.lastVisit), const Color(0xFFFF00D4)),
                    const SizedBox(height: 20),
                    const Text('Loyalty Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Row(children: [
                        const Icon(LucideIcons.star, size: 14, color: Color(0xFFFFD700)),
                        const SizedBox(width: 4),
                        Text('${c.points} pts', style: const TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
                      ]),
                      if (c.tier != LoyaltyTier.platinum)
                        Text('$nextTierPoints to next tier', style: const TextStyle(fontSize: 10, color: Colors.white38)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: progress, backgroundColor: tierColor.withValues(alpha: 0.1), valueColor: AlwaysStoppedAnimation<Color>(tierColor), minHeight: 8),
                    ),
                    const SizedBox(height: 24),
                    const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 12),
                    _actionBtn('Award Bonus Points', LucideIcons.gift, const Color(0xFFFFD700)),
                    const SizedBox(height: 10),
                    _actionBtn('Send Promo', LucideIcons.mail, const Color(0xFF00D2FF)),
                    const SizedBox(height: 10),
                    _actionBtn('View History', LucideIcons.history, const Color(0xFF6C63FF)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Row(children: [
      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, size: 14, color: color)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.white38)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    ]);
  }

  Widget _actionBtn(String label, IconData icon, Color color) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label action triggered')),
          );
        },
        icon: Icon(icon, size: 14, color: color),
        label: Text(label, style: TextStyle(color: color, fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color.withValues(alpha: 0.3))),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _statPill(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Row(children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _AddCustomerDialog extends StatefulWidget {
  final Function(String name, String email) onSave;
  const _AddCustomerDialog({required this.onSave});

  @override
  State<_AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends State<_AddCustomerDialog> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassBox(
        width: 400,
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add New Customer', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _textField('Full Name', _nameController, LucideIcons.user),
            const SizedBox(height: 16),
            _textField('Email Address', _emailController, LucideIcons.mail),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    if (_nameController.text.isNotEmpty && _emailController.text.isNotEmpty) {
                      widget.onSave(_nameController.text, _emailController.text);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFF6C63FF))),
                  ),
                  child: const Text('Add Customer', style: TextStyle(color: Color(0xFF6C63FF))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 18, color: const Color(0xFF6C63FF)),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}
