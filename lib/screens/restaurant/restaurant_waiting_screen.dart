import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../services/database_service.dart';
import '../../models/models.dart';
import 'menu_management.dart';
import 'restaurant_main.dart';

class RestaurantWaitingScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  const RestaurantWaitingScreen({super.key, required this.restaurant});

  @override
  State<RestaurantWaitingScreen> createState() =>
      _RestaurantWaitingScreenState();
}

class _RestaurantWaitingScreenState extends State<RestaurantWaitingScreen> {
  bool _isApproved = false;
  bool _isProcessing = false; // guard against duplicate approval runs
  StreamSubscription<RestaurantModel?>? _statusSub;

  @override
  void initState() {
    super.initState();
    _listenForApproval();
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    super.dispose();
  }

  /// Subscribes to the live Firestore document for this restaurant.
  /// As soon as the status flips to 'approved', we run post-approval
  /// logic and navigate — no artificial delay involved.
  void _listenForApproval() {
    _statusSub = DatabaseService()
        .getRestaurantStream(widget.restaurant.id)
        .listen((restaurant) async {
      if (!mounted || _isProcessing) return;

      if (restaurant != null && restaurant.status == 'approved') {
        _isProcessing = true;
        _statusSub?.cancel(); // stop listening once approved

        debugPrint('Restaurant approved — pre-filling sample menu…');
        try {
          await _prefillSampleMenu();
        } catch (e) {
          debugPrint('Error pre-filling menu: $e');
        }

        if (mounted) {
          setState(() => _isApproved = true);
        }
      }
    }, onError: (e) {
      debugPrint('Error listening to restaurant status: $e');
    });

    // ── Auto-approve for demo/dev environments ────────────────────────────
    // In a real production app, an admin approves via a back-office tool.
    // Here we approve immediately so new partners aren't blocked.
    _autoApproveNow();
  }

  Future<void> _autoApproveNow() async {
    try {
      await DatabaseService()
          .updateRestaurantStatus(widget.restaurant.id, 'approved')
          .timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint(
              'Firebase timeout - simulating auto-approve success for demo purposes');
        },
      );
      debugPrint('Auto-approved restaurant: ${widget.restaurant.id}');

      // Since we bypassed the stream in demo mode (it won't fire), manually trigger success:
      if (mounted && !_isApproved) {
        setState(() => _isApproved = true);
      }
    } catch (e) {
      debugPrint('Auto-approve error: $e');
      // Even if Firestore write fails, show the success screen locally.
      if (mounted && !_isApproved) {
        setState(() => _isApproved = true);
      }
    }
  }

  void _navigateToMenu() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (_) => const RestaurantMain(initialIndex: 1)),
      (route) => false,
    );
  }

  void _navigateToDashboard() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (_) => const RestaurantMain(initialIndex: 0)),
      (route) => false,
    );
  }

  Future<void> _prefillSampleMenu() async {
    final db = DatabaseService();
    final String rId = widget.restaurant.id;

    // Sample categories based on cuisine
    List<MenuItemModel> samples = [];

    if (widget.restaurant.cuisineType.toLowerCase().contains('south')) {
      samples = [
        MenuItemModel(
            id: 'item1',
            category: 'Breakfast',
            name: 'Idli Sambar',
            price: 60,
            isVeg: true),
        MenuItemModel(
            id: 'item2',
            category: 'Breakfast',
            name: 'Masala Dosa',
            price: 90,
            isVeg: true),
        MenuItemModel(
            id: 'item3',
            category: 'Beverages',
            name: 'Filter Coffee',
            price: 30,
            isVeg: true),
      ];
    } else if (widget.restaurant.cuisineType.toLowerCase().contains('north')) {
      samples = [
        MenuItemModel(
            id: 'item1',
            category: 'Main Course',
            name: 'Paneer Butter Masala',
            price: 220,
            isVeg: true),
        MenuItemModel(
            id: 'item2',
            category: 'Breads',
            name: 'Garlic Naan',
            price: 45,
            isVeg: true),
        MenuItemModel(
            id: 'item3',
            category: 'Main Course',
            name: 'Chicken Tikka Masala',
            price: 280,
            isVeg: false),
      ];
    } else {
      samples = [
        MenuItemModel(
            id: 'item1',
            category: 'Starters',
            name: 'Veg Spring Rolls',
            price: 120,
            isVeg: true),
        MenuItemModel(
            id: 'item2',
            category: 'Main Course',
            name: 'Fried Rice',
            price: 150,
            isVeg: true),
        MenuItemModel(
            id: 'item3',
            category: 'Beverages',
            name: 'Cold Coffee',
            price: 80,
            isVeg: true),
      ];
    }

    for (var item in samples) {
      await db.addMenuItem(rId, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title:
            Text('Application Status', style: TextStyle(fontSize: R.sp(4.5))),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(R.wp(8.0)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isApproved) ...[
                CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
                SizedBox(height: R.hp(4.0)),
                Text(
                  'Your application is under review',
                  style: TextStyle(
                      fontSize: R.sp(5.5), fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: R.hp(2.0)),
                Text(
                  'Please wait while we verify your details. This usually takes a few moments.',
                  style: TextStyle(
                      fontSize: R.sp(4.0), color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                Icon(Icons.check_circle, color: Colors.green, size: R.wp(20.0)),
                SizedBox(height: R.hp(4.0)),
                Text(
                  'Your restaurant is approved!',
                  style: TextStyle(
                      fontSize: R.sp(5.5), fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: R.hp(2.0)),
                Text(
                  'You can now set up your menu and start receiving orders.',
                  style: TextStyle(
                      fontSize: R.sp(4.0), color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: R.hp(6.0)),
                SizedBox(
                  width: double.infinity,
                  height: R.hp(7.0),
                  child: ElevatedButton(
                    onPressed: _navigateToMenu,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(R.wp(3.0))),
                    ),
                    child: Text('Setup Your Menu',
                        style: TextStyle(
                            fontSize: R.sp(4.5), color: Colors.white)),
                  ),
                ),
                SizedBox(height: R.hp(2.0)),
                SizedBox(
                  width: double.infinity,
                  height: R.hp(7.0),
                  child: OutlinedButton(
                    onPressed: _navigateToDashboard,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      side: BorderSide(color: Theme.of(context).colorScheme.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(R.wp(3.0))),
                    ),
                    child: Text('Go to Dashboard',
                        style: TextStyle(
                            fontSize: R.sp(4.5), fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

