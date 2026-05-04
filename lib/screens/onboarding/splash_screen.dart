import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import '../../models/models.dart';
import '../customer/customer_main.dart';
import '../restaurant/restaurant_main.dart';
import '../restaurant/restaurant_partner_page.dart';
import '../restaurant/restaurant_waiting_screen.dart';
import '../restaurant/menu_management.dart';
import '../agent/agent_main.dart';
import '../../providers/user_provider.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
    _checkAuth();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _checkAuth() async {
    // Brief splash display then navigate
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    final dbService = Provider.of<DatabaseService>(context, listen: false);

    if (authService.isLoggedIn) {
      UserModel? user = await dbService.getUserProfile(authService.uid!);
      if (user != null) {
        _navigateByRole(user.role);
      } else {
        _navigateToLogin();
      }
    } else {
      _navigateToLogin();
    }
  }

  void _navigateByRole(String role) {
    Widget nextScreen;
    switch (role) {
      case 'customer':
        nextScreen = const CustomerMain();
        break;
      case 'restaurant':
        // Wait, for splash screen, we need to do async check as well. Let's redirect to a helper.
        _navigateRestaurant(context);
        return;
      case 'agent':
        nextScreen = const AgentMain();
        break;
      default:
        nextScreen = const LoginScreen(town: '');
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => nextScreen),
    );
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen(town: '')),
    );
  }

  Future<void> _navigateRestaurant(BuildContext context) async {
    final userProv = Provider.of<UserProvider>(context, listen: false);
    final phone = userProv.phone;
    final restaurantStream = DatabaseService().getRestaurantStream(phone);
    final restaurant = await restaurantStream.first;

    if (!context.mounted) return;

    Widget next;
    if (restaurant == null) {
      next = const RestaurantPartnerPage();
    } else if (restaurant.status == 'pending') {
      next = RestaurantWaitingScreen(restaurant: restaurant);
    } else {
      final menuItems = await DatabaseService().getMenuForRestaurant(phone).first;
      if (menuItems.isEmpty) {
        next = const MenuManagement();
      } else {
        next = const RestaurantMain();
      }
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Logo ───────────────────────────────────────
              Image.asset(
                'assets/images/bitex99_logo.png',
                width: 200,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              // ── Tagline ────────────────────────────────────
              const Text(
                'Your Town. Your Food.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 15,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 48),
              // ── Loading indicator ──────────────────────────
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
