import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pos/widgets/glass_box.dart';
import 'package:pos/screens/dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _passwordController = TextEditingController();
  bool _isError = false;
  bool _obscureText = true;
  bool _rememberMe = false;
  bool _isVerifying = false;

  void _login() async {
    if (_passwordController.text == 'admin123') {
      setState(() {
        _isVerifying = true;
        _isError = false;
      });

      // Simulate biometric/secure verification delay
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const DashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      setState(() {
        _isError = true;
      });
    }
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
        child: Center(
          child: SingleChildScrollView(
            child: SizedBox(
              width: 450,
              child: GlassBox(
                padding: const EdgeInsets.all(50),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.cyan.withValues(alpha: 0.3)),
                      ),
                      child: const Icon(LucideIcons.shieldCheck, color: Colors.cyan, size: 50),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Antigravity POS',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Terminal Access Control',
                      style: TextStyle(color: Colors.white38, fontSize: 14),
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscureText,
                      enabled: !_isVerifying,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Admin Access Key',
                        hintStyle: const TextStyle(color: Colors.white24),
                        prefixIcon: const Icon(LucideIcons.lock, size: 20, color: Colors.cyan),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                            size: 20,
                            color: Colors.white24,
                          ),
                          onPressed: () => setState(() => _obscureText = !_obscureText),
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: Colors.cyan),
                        ),
                        errorText: _isError ? 'Invalid access credentials' : null,
                      ),
                      onSubmitted: (_) => _isVerifying ? null : _login(),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Checkbox(
                                value: _rememberMe,
                                onChanged: _isVerifying ? null : (val) => setState(() => _rememberMe = val!),
                                activeColor: Colors.cyan,
                                side: const BorderSide(color: Colors.white24),
                              ),
                              const Flexible(
                                child: Text('Remember Terminal', style: TextStyle(color: Colors.white54, fontSize: 13), overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _isVerifying ? null : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Forgot Key flow initiated')),
                            );
                          },
                          child: const Text('Forgot Key?', style: TextStyle(color: Colors.cyan, fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isVerifying ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan.withValues(alpha: 0.2),
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: const BorderSide(color: Colors.cyan),
                          ),
                          elevation: 0,
                        ),
                        child: _isVerifying
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  const Text(
                                    'Verifying Identity...',
                                    style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ],
                              )
                            : const Text(
                                'Unlock Terminal',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

