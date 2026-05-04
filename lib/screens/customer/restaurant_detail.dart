import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import 'cart_screen.dart';

class RestaurantDetail extends StatefulWidget {
  final RestaurantModel restaurant;
  const RestaurantDetail({super.key, required this.restaurant});

  @override
  State<RestaurantDetail> createState() => _RestaurantDetailState();
}

class _RestaurantDetailState extends State<RestaurantDetail> {
  final Map<String, int> cartItems = {};

  double get _cartTotal {
    double total = 0;
    for (var item in _menuItems) {
      final count = cartItems[item['name']] ?? 0;
      total += count * (item['price'] as double);
    }
    return total;
  }

  final List<Map<String, dynamic>> _menuItems = [
    {
      'name': 'Special Masala Dosa',
      'desc': 'Golden crispy dosa with potato mash',
      'price': 60.0,
      'special': true
    },
    {
      'name': 'Idli Vada Combo',
      'desc': '2 Idli, 1 Vada with sambar & chutney',
      'price': 50.0,
      'special': false
    },
    {
      'name': 'Filter Coffee',
      'desc': 'Authentic south Indian coffee',
      'price': 20.0,
      'special': false
    },
    {
      'name': 'Plain Roti',
      'desc': 'Soft wheat roti with dal',
      'price': 40.0,
      'special': false,
      'soldOut': true
    },
  ];

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final int itemCount = cartItems.values.fold(0, (a, b) => a + b);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image
            Container(
              height: R.hp(28.0),
              width: double.infinity,
              color: Theme.of(context).colorScheme.primary,
              child: Stack(
                children: [
                  Center(
                      child: Icon(Icons.restaurant,
                          size: R.wp(20.0), color: Colors.white)),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.4)
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: R.hp(5.0),
                    left: R.wp(4.0),
                    child: SafeArea(
                      child: IconButton(
                        icon: Icon(Icons.arrow_back,
                            color: Colors.white, size: R.wp(6.5)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: R.hp(2.0),
                    left: R.wp(5.0),
                    right: R.wp(5.0),
                    child: Text(
                      widget.restaurant.shopName,
                      style: TextStyle(
                        fontSize: R.sp(6.0),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Restaurant info
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: R.wp(5.0), vertical: R.hp(2.0)),
              child: Row(
                children: [
                  Icon(Icons.verified, color: Colors.blue, size: R.wp(5.0)),
                  SizedBox(width: R.wp(1.5)),
                  Text(
                    'FSSAI Licensed',
                    style: TextStyle(
                        fontSize: R.sp(3.5), color: AppTheme.greyColor),
                  ),
                  const Spacer(),
                  Icon(Icons.star, color: Colors.orange, size: R.wp(5.0)),
                  SizedBox(width: R.wp(1.0)),
                  Text(
                    '4.5 (500+ ratings)',
                    style: TextStyle(
                        fontSize: R.sp(3.5), color: AppTheme.greyColor),
                  ),
                ],
              ),
            ),
            Divider(height: R.hp(1.0)),
            // Menu section
            Padding(
              padding: EdgeInsets.all(R.wp(5.0)),
              child: Text(
                'Menu',
                style:
                    TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
              ),
            ),
            ...(_menuItems.map((item) => _buildMenuItem(item)).toList()),
            SizedBox(height: R.hp(12.0)), // space for floating cart bar
          ],
        ),
      ),
      bottomNavigationBar: itemCount > 0
          ? Container(
              height: R.hp(8.0),
              margin: EdgeInsets.all(R.wp(4.0)),
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(R.wp(3.0)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$itemCount Item${itemCount > 1 ? "s" : ""} | ₹ ${_cartTotal.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: R.sp(4.2)),
                    ),
                    Text(
                      'View Cart →',
                      style: TextStyle(
                          fontSize: R.sp(4.2), fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item) {
    bool isSoldOut = item['soldOut'] == true;
    bool isSpecial = item['special'] == true;
    int count = cartItems[item['name']] ?? 0;

    return Opacity(
      opacity: isSoldOut ? 0.5 : 1.0,
      child: Container(
        height: R.hp(11.0),
        margin:
            EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(0.8)),
        padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(R.wp(3.5)),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSpecial)
                    Text(
                      'Special',
                      style: TextStyle(
                        fontSize: R.sp(3.0),
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  Text(
                    item['name'],
                    style: TextStyle(
                        fontSize: R.sp(4.2), fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '₹ ${item['price'].toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: R.sp(4.2),
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSoldOut)
              Text(
                'Sold Out',
                style: TextStyle(
                  fontSize: R.sp(3.5),
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              )
            else if (count == 0)
              SizedBox(
                width: R.wp(22.0),
                height: R.hp(5.0),
                child: OutlinedButton(
                  onPressed: () => setState(() => cartItems[item['name']] = 1),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Theme.of(context).colorScheme.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(R.wp(2.5)),
                    ),
                  ),
                  child: Text(
                    'Add',
                    style: TextStyle(
                        fontSize: R.sp(4.0), color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              )
            else
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() {
                      if (count > 1) {
                        cartItems[item['name']] = count - 1;
                      } else {
                        cartItems.remove(item['name']);
                      }
                    }),
                    child: Icon(Icons.remove_circle,
                        color: Theme.of(context).colorScheme.primary, size: R.wp(6.5)),
                  ),
                  SizedBox(width: R.wp(2.0)),
                  Text(
                    '$count',
                    style: TextStyle(
                        fontSize: R.sp(4.5), fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: R.wp(2.0)),
                  GestureDetector(
                    onTap: () =>
                        setState(() => cartItems[item['name']] = count + 1),
                    child: Icon(Icons.add_circle,
                        color: Theme.of(context).colorScheme.primary, size: R.wp(6.5)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

