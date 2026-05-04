import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';

class OrderTracking extends StatelessWidget {
  const OrderTracking({super.key});

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(R.hp(8.0)),
        child: AppBar(
          toolbarHeight: R.hp(8.0),
          title: Text('Track Order', style: TextStyle(fontSize: R.sp(5.0))),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(2.5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent card
            Container(
              height: R.hp(10.0),
              padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(R.wp(3.5)),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: R.wp(6.0),
                    backgroundColor: Colors.grey.shade200,
                    child: Icon(Icons.delivery_dining, size: R.wp(6.5), color: Theme.of(context).colorScheme.primary),
                  ),
                  SizedBox(width: R.wp(4.0)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Suresh Kumar',
                          style: TextStyle(fontSize: R.sp(4.2), fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Your Delivery Partner',
                          style: TextStyle(fontSize: R.sp(3.5), color: AppTheme.greyColor),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.call, color: Colors.green, size: R.wp(6.5)),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            SizedBox(height: R.hp(2.5)),
            // OTP Box
            Center(
              child: Container(
                width: R.wp(55.0),
                height: R.hp(14.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(R.wp(3.5)),
                  border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Delivery OTP',
                      style: TextStyle(fontSize: R.sp(3.5), color: AppTheme.greyColor),
                    ),
                    SizedBox(height: R.hp(0.5)),
                    Text(
                      '7 4 2 1',
                      style: TextStyle(
                        fontSize: R.sp(10.0),
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: R.hp(2.5)),
            Text(
              'Order Status',
              style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
            ),
            SizedBox(height: R.hp(2.0)),
            _buildStatusStep(context, 'Order Confirmed', '10:30 AM', true),
            _buildConnector(),
            _buildStatusStep(context, 'Preparing your food', '10:35 AM', true),
            _buildConnector(),
            _buildStatusStep(context, 'Agent assigned & on the way', 'In progress', false, isActive: true),
            _buildConnector(),
            _buildStatusStep(context, 'Order arriving', '---', false),
            SizedBox(height: R.hp(2.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusStep(BuildContext context, String title, String time, bool isDone,
      {bool isActive = false}) {
    R.init(context);
    return Row(
      children: [
        Container(
          width: R.wp(9.0),
          height: R.wp(9.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone
                ? Colors.green
                : isActive
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade200,
          ),
          child: Icon(
            isDone ? Icons.check : (isActive ? Icons.circle : Icons.circle_outlined),
            color: isDone || isActive ? Colors.white : Colors.grey,
            size: R.wp(4.5),
          ),
        ),
        SizedBox(width: R.wp(4.0)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: R.sp(3.5),
                  fontWeight: isDone || isActive ? FontWeight.bold : FontWeight.normal,
                  color: isDone || isActive ? AppTheme.textColor : AppTheme.greyColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                time,
                style: TextStyle(fontSize: R.sp(3.0), color: AppTheme.greyColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnector() {
    return Padding(
      padding: EdgeInsets.only(left: R.wp(4.5)),
      child: Container(
        width: 2,
        height: 24,
        color: Colors.grey.shade300,
      ),
    );
  }
}

