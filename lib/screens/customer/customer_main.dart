import 'package:flutter/material.dart';
import 'customer_home.dart';
import 'cart_screen.dart';
import 'order_tracking.dart';
import '../../utils/responsive.dart';

class CustomerMain extends StatefulWidget {
  const CustomerMain({super.key});

  @override
  State<CustomerMain> createState() => _CustomerMainState();
}

class _CustomerMainState extends State<CustomerMain> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const CustomerHome(),
    const CartScreen(),
    const OrderTracking(),
  ];

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SizedBox(
        height: R.hp(9.0),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          iconSize: R.wp(7.0),
          selectedFontSize: R.sp(3.0),
          unselectedFontSize: R.sp(3.0),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          ],
        ),
      ),
    );
  }
}
