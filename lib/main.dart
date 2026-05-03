import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:pos/theme/app_theme.dart';
import 'package:pos/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/.env");
  
  // Initialize Stripe
  Stripe.publishableKey = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
  await Stripe.instance.applySettings();

  runApp(
    const ProviderScope(
      child: AntigravityPOS(),
    ),
  );
}

class AntigravityPOS extends StatelessWidget {
  const AntigravityPOS({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Antigravity POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AdminLoginScreen(),
    );
  }
}
