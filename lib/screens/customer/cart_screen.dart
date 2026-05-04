import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import 'order_tracking.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(R.hp(8.0)),
        child: AppBar(
          toolbarHeight: R.hp(8.0),
          title: Text('Your Cart', style: TextStyle(fontSize: R.sp(5.0))),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(2.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cart items
                  _buildCartItem(context, 'Special Masala Dosa', 2, 120.0),
                  _buildCartItem(context, 'Filter Coffee', 1, 20.0),
                  SizedBox(height: R.hp(2.5)),
                  // Address
                  Text(
                    'Delivery Address',
                    style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: R.hp(1.5)),
                  SizedBox(
                    height: R.hp(7.5),
                    child: TextField(
                      style: TextStyle(fontSize: R.sp(4.0)),
                      decoration: InputDecoration(
                        hintText: 'Enter landmark (e.g. Near Bus Stand)',
                        hintStyle: TextStyle(fontSize: R.sp(4.0)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(R.wp(3.0)),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: R.wp(4.0),
                          vertical: R.hp(2.0),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: R.hp(2.5)),
                  // Payment
                  Text(
                    'Payment Options',
                    style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: R.hp(1.5)),
                  _buildPaymentTile(context, 'UPI (GPay, PhonePe)', Icons.account_balance_wallet, true),
                  _buildPaymentTile(context, 'Cash on Delivery', Icons.money, false),
                  SizedBox(height: R.hp(2.5)),
                  // Bill summary
                  Text(
                    'Bill Details',
                    style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: R.hp(1.5)),
                  _buildBillRow(context, 'Item Total', '₹ 140'),
                  _buildBillRow(context, 'Delivery Fee', '₹ 20'),
                  _buildBillRow(context, 'Taxes', '₹ 8'),
                  Divider(height: R.hp(3.0)),
                  _buildBillRow(context, 'Total Pay', '₹ 168', isTotal: true),
                  SizedBox(height: R.hp(2.5)),
                ],
              ),
            ),
          ),
          // Place Order
          Container(
            padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(2.0)),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black12)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: R.hp(7.5),
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrderTracking()),
                ),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(R.wp(3.0)),
                  ),
                ),
                child: Text(
                  'Confirm Order  ₹ 168',
                  style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, String name, int qty, double total) {
    R.init(context);
    return Container(
      height: R.hp(9.0),
      margin: EdgeInsets.only(bottom: R.hp(1.5)),
      padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(R.wp(3.5)),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$qty × $name',
              style: TextStyle(fontSize: R.sp(4.2), fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '₹ ${total.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: R.sp(4.2),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTile(BuildContext context, String title, IconData icon, bool selected) {
    R.init(context);
    return Container(
      height: R.hp(9.5),
      margin: EdgeInsets.only(bottom: R.hp(1.5)),
      padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(R.wp(3.5)),
        border: Border.all(
          color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
          width: selected ? 2 : 1,
        ),
        color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.05) : Colors.white,
      ),
      child: Row(
        children: [
          Icon(icon, size: R.wp(6.5), color: selected ? Theme.of(context).colorScheme.primary : AppTheme.greyColor),
          SizedBox(width: R.wp(3.0)),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: R.sp(4.5),
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? Theme.of(context).colorScheme.primary : AppTheme.textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (selected) Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: R.wp(6.5)),
        ],
      ),
    );
  }

  Widget _buildBillRow(BuildContext context, String label, String value, {bool isTotal = false}) {
    R.init(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: R.hp(0.8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? R.sp(5.5) : R.sp(4.0),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? R.sp(5.5) : R.sp(4.0),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Theme.of(context).colorScheme.primary : AppTheme.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

