import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import 'active_delivery.dart';

class AvailableOrders extends StatelessWidget {
  const AvailableOrders({super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(R.hp(8.0)),
        child: AppBar(
          toolbarHeight: R.hp(8.0),
          title: Text('Available Orders', style: TextStyle(fontSize: R.sp(5.0))),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(2.0)),
        children: [
          _buildOrderCard(
            context,
            restaurant: 'Hotel Annapurna',
            restLoc: 'Sandalwood Road, KR Nagar',
            custLoc: 'Near Bus Stand, KR Nagar',
            payout: '₹ 25.00',
            items: 'Masala Dosa × 2, Coffee × 1',
          ),
          _buildOrderCard(
            context,
            restaurant: 'Udupi Upahara',
            restLoc: 'Station Circle',
            custLoc: 'Police Quarters, KR Nagar',
            payout: '₹ 30.00',
            items: 'Idli × 4, Vada × 2',
          ),
          _buildOrderCard(
            context,
            restaurant: 'Sri Ram Tiffin',
            restLoc: 'Main Road, KR Nagar',
            custLoc: 'HP Petrol Bunk Area',
            payout: '₹ 22.00',
            items: 'Roti × 3, Dal Fry',
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context, {
    required String restaurant,
    required String restLoc,
    required String custLoc,
    required String payout,
    required String items,
  }) {
    R.init(context);
    return Container(
      height: R.hp(18.0),
      margin: EdgeInsets.only(bottom: R.hp(2.0)),
      padding: EdgeInsets.all(R.wp(4.0)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(R.wp(3.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Pickup
          Row(
            children: [
              Icon(Icons.store, color: Theme.of(context).colorScheme.primary, size: R.wp(6.5)),
              SizedBox(width: R.wp(3.0)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant,
                      style: TextStyle(fontSize: R.sp(4.5), fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      restLoc,
                      style: TextStyle(fontSize: R.sp(4.0), color: AppTheme.greyColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Arrow
          Padding(
            padding: EdgeInsets.only(left: R.wp(2.0)),
            child: Icon(Icons.arrow_downward, size: R.wp(5.0), color: Colors.grey),
          ),
          // Drop
          Row(
            children: [
              Icon(Icons.location_on, color: Colors.green, size: R.wp(6.5)),
              SizedBox(width: R.wp(3.0)),
              Expanded(
                child: Text(
                  custLoc,
                  style: TextStyle(fontSize: R.sp(4.0), color: AppTheme.greyColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          // Payout + Accept
          Row(
            children: [
              Text(
                'Payout: $payout',
                style: TextStyle(
                  fontSize: R.sp(5.0),
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const Spacer(),
              SizedBox(
                height: R.hp(6.5),
                width: R.wp(35.0),
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ActiveDelivery()),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(R.wp(3.0)),
                    ),
                  ),
                  child: Text('Accept', style: TextStyle(fontSize: R.sp(4.5))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

