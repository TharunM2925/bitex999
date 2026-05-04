import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../providers/user_provider.dart';
import '../../services/database_service.dart';
import '../../models/models.dart';
import '../onboarding/login_screen.dart';

class RestaurantDashboard extends StatelessWidget {
  const RestaurantDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final userProv = Provider.of<UserProvider>(context);
    final restaurantId = userProv.phone;
    final db = DatabaseService();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(R.hp(8.0)),
        child: AppBar(
          toolbarHeight: R.hp(8.0),
          backgroundColor: Colors.black,
          title: Image.asset(
            'assets/images/bitex99_logo.png',
            height: 24,
            fit: BoxFit.contain,
          ),
          actions: [
            StreamBuilder<RestaurantModel?>(
              stream: db.getRestaurantStream(restaurantId),
              builder: (context, snapshot) {
                final restaurant = snapshot.data;
                final isOpen = restaurant?.isOpen ?? false;
                return Padding(
                  padding: EdgeInsets.only(right: R.wp(2.0)),
                  child: Row(
                    children: [
                      Container(
                        width: R.wp(2.0),
                        height: R.wp(2.0),
                        decoration: BoxDecoration(
                          color: isOpen ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: R.wp(2.0)),
                      Text(
                        isOpen ? 'Online' : 'Offline',
                        style: TextStyle(fontSize: R.sp(3.5), color: isOpen ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                      ),
                      Switch(
                        value: isOpen,
                        onChanged: (val) => db.toggleRestaurantOnlineStatus(restaurantId, val),
                        activeColor: Colors.green,
                        activeTrackColor: Colors.green.withOpacity(0.3),
                        inactiveThumbColor: Colors.red,
                        inactiveTrackColor: Colors.red.withOpacity(0.3),
                      ),
                    ],
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.logout, size: R.wp(6.0), color: Colors.red),
              onPressed: () {
                userProv.logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen(town: '')),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: db.getOrdersForRestaurant(restaurantId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary));
          }
          final orders = snapshot.data ?? [];
          
          // Calculate stats
          final today = DateTime.now();
          final todayOrders = orders.where((o) => o.createdAt.day == today.day && o.createdAt.month == today.month && o.createdAt.year == today.year).toList();
          final revenue = todayOrders.where((o) => o.status == 'delivered').fold(0.0, (sum, o) => sum + o.totalAmount);
          
          // Filter active orders
          final activeOrders = orders.where((o) => o.status != 'delivered' && o.status != 'cancelled').toList();

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(2.5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats row
                Row(
                  children: [
                    Expanded(child: _buildStatCard(context, 'Today\'s Orders', '${todayOrders.length}', Colors.blue, Icons.receipt_long)),
                    SizedBox(width: R.wp(4.0)),
                    Expanded(child: _buildStatCard(context, 'Revenue', '₹ ${revenue.toStringAsFixed(0)}', Colors.green, Icons.currency_rupee)),
                  ],
                ),
                SizedBox(height: R.hp(2.5)),
                // Active orders label
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Active Orders',
                      style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${activeOrders.length} Pending',
                      style: TextStyle(fontSize: R.sp(3.5), color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                SizedBox(height: R.hp(1.5)),
                if (activeOrders.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: R.hp(10.0)),
                      child: Column(
                        children: [
                          Icon(Icons.inbox, size: R.wp(15.0), color: Colors.grey.shade300),
                          SizedBox(height: R.hp(2.0)),
                          Text('No active orders', style: TextStyle(fontSize: R.sp(4.5), color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  ...activeOrders.map((order) => _buildOrderCard(context, order, db)),
                SizedBox(height: R.hp(2.5)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, Color color, IconData icon) {
    return Container(
      height: R.hp(13.0),
      padding: EdgeInsets.all(R.wp(4.0)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(R.wp(3.5)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: R.wp(6.5)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: R.sp(3.5), color: Colors.grey.shade600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: R.sp(6.0),
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order, DatabaseService db) {
    Color statusColor = order.status == 'received'
        ? Colors.blue
        : order.status == 'preparing'
            ? Colors.orange
            : Colors.green;

    String itemsText = order.items.map((i) => '${i['name']} × ${i['quantity']}').join(', ');

    return Container(
      margin: EdgeInsets.only(bottom: R.hp(2.0)),
      padding: EdgeInsets.all(R.hp(2.0)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(R.wp(3.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ORDER #${order.id.substring(order.id.length - 4).toUpperCase()}',
                style: TextStyle(fontSize: R.sp(4.0), fontWeight: FontWeight.bold),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: R.wp(2.0), vertical: R.hp(0.3)),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: TextStyle(fontSize: R.sp(3.0), color: statusColor, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          SizedBox(height: R.hp(1.0)),
          Text(
            itemsText,
            style: TextStyle(fontSize: R.sp(3.8), color: Colors.black87),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: R.hp(0.8)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Amount: ₹ ${order.totalAmount.toStringAsFixed(0)}',
                style: TextStyle(fontSize: R.sp(4.0), fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
              ),
              Text(
                order.paymentMethod,
                style: TextStyle(fontSize: R.sp(3.5), color: Colors.grey),
              ),
            ],
          ),
          SizedBox(height: R.hp(1.5)),
          if (order.status == 'received')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => db.updateOrderStatus(order.id, 'cancelled'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.wp(2.0))),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                SizedBox(width: R.wp(4.0)),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => db.updateOrderStatus(order.id, 'preparing'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.wp(2.0))),
                    ),
                    child: const Text('Accept', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          else if (order.status == 'preparing')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => db.updateOrderStatus(order.id, 'pickup_ready'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.wp(2.0))),
                ),
                child: const Text('Mark as Ready', style: TextStyle(color: Colors.white)),
              ),
            )
          else if (order.status == 'pickup_ready')
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(R.wp(3.0)),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(R.wp(2.0)),
              ),
              child: Column(
                children: [
                  Text(
                    'WAITING FOR PICKUP',
                    style: TextStyle(fontSize: R.sp(3.5), fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  SizedBox(height: R.hp(0.5)),
                  Text(
                    'Pickup Code: ${order.pickupCode}',
                    style: TextStyle(fontSize: R.sp(4.5), fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}


