import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:pos/screens/home_view.dart';
import 'package:pos/screens/terminal_view.dart';
import 'package:pos/screens/analytics_view.dart';
import 'package:pos/screens/inventory_view.dart';
import 'package:pos/screens/customers_view.dart';
import 'package:pos/screens/insights_view.dart';
import 'package:pos/screens/wallet_view.dart';
import 'package:pos/screens/settings_view.dart';
import 'package:pos/screens/login_screen.dart';
import 'package:pos/screens/shop_preview_view.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  final List<Widget> _views = const [
    HomeView(),
    TerminalView(),
    AnalyticsView(),
    InventoryView(),
    CustomersView(),
    InsightsView(),
    WalletView(),
    ShopPreviewView(),
    SettingsView(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(icon: LucideIcons.layoutDashboard, label: 'Home'),
    _NavItem(icon: LucideIcons.scanLine, label: 'Terminal'),
    _NavItem(icon: LucideIcons.barChart3, label: 'Analytics'),
    _NavItem(icon: LucideIcons.package, label: 'Inventory'),
    _NavItem(icon: LucideIcons.users, label: 'Customers'),
    _NavItem(icon: LucideIcons.brain, label: 'Insights'),
    _NavItem(icon: LucideIcons.bitcoin, label: 'Wallet'),
    _NavItem(icon: LucideIcons.globe, label: 'Web Shop'),
    _NavItem(icon: LucideIcons.settings, label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    _fadeController.reverse().then((_) {
      setState(() => _selectedIndex = index);
      _fadeController.forward();
    });
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: GlassBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(LucideIcons.logOut, color: Colors.redAccent, size: 40),
              ),
              const SizedBox(height: 20),
              const Text('Confirm Logout', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Are you sure you want to exit?', style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      ctx,
                      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                      (_) => false,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.redAccent)),
                    ),
                    child: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
          ),
        ),
        child: Row(
          children: [
            _buildSidebar(),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: _views[_selectedIndex],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 90,
      margin: const EdgeInsets.all(16),
      child: GlassBox(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: Column(
          children: [
            // Logo
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00D2FF), Color(0xFF6C63FF)]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(LucideIcons.zap, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 28),
            // Nav items
            Expanded(
              child: ListView.separated(
                itemCount: _navItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (_, i) => _buildNavItem(i),
              ),
            ),
            const Divider(color: Colors.white12, height: 24),
            // Logout button
            _buildLogoutButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isSelected = _selectedIndex == index;
    return Tooltip(
      message: item.label,
      preferBelow: false,
      child: GestureDetector(
        onTap: () => _switchTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF00D2FF).withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? const Color(0xFF00D2FF).withValues(alpha: 0.5) : Colors.transparent,
            ),
            boxShadow: isSelected
                ? [BoxShadow(color: const Color(0xFF00D2FF).withValues(alpha: 0.2), blurRadius: 12)]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.icon,
                size: 22,
                color: isSelected ? const Color(0xFF00D2FF) : Colors.white.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFF00D2FF) : Colors.white.withValues(alpha: 0.35),
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Tooltip(
      message: 'Logout',
      child: GestureDetector(
        onTap: _logout,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.logOut, size: 20, color: Colors.redAccent.withValues(alpha: 0.7)),
              const SizedBox(height: 4),
              Text('Logout', style: TextStyle(fontSize: 9, color: Colors.redAccent.withValues(alpha: 0.7))),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
