import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/database_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import 'restaurant_detail.dart';
import '../onboarding/login_screen.dart';
import '../../providers/user_provider.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final List<String> categories = ['Meals', 'Tiffin', 'Snacks', 'Sweets', 'Beverages'];
  String selectedCategory = 'Meals';

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final dbService = Provider.of<DatabaseService>(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(R.hp(8.0)),
        child: AppBar(
          toolbarHeight: R.hp(8.0),
          backgroundColor: Colors.black,
          title: Row(
            children: [
              // Logo
              Image.asset(
                'assets/images/bitex99_logo.png',
                height: 22,
                fit: BoxFit.contain,
              ),
            ],
          ),
          actions: [
            // Location pill
            Container(
              margin: EdgeInsets.only(right: R.wp(2.0)),
              padding: EdgeInsets.symmetric(horizontal: R.wp(2.0), vertical: R.hp(0.6)),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, size: R.wp(3.8), color: Colors.red),
                  SizedBox(width: R.wp(1.0)),
                  Text(
                    'KR Nagar',
                    style: TextStyle(fontSize: R.sp(3.5), color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.search, size: R.wp(6.5), color: Colors.white),
              onPressed: () {},
            ),
            IconButton(
              icon: Icon(Icons.logout, size: R.wp(6.5), color: Colors.red),
              onPressed: () {
                context.read<UserProvider>().logout();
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBannerCarousel(),
            SizedBox(height: R.hp(2.5)),
            _buildCategoryRow(),
            SizedBox(height: R.hp(2.5)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: R.wp(5.0)),
              child: Text(
                'Restaurants near you',
                style: TextStyle(fontSize: R.sp(5.0), fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: R.hp(1.5)),
            StreamBuilder<List<RestaurantModel>>(
              stream: dbService.getRestaurantsByTown('KR Nagar'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'No restaurants yet in your town!',
                      style: TextStyle(fontSize: R.sp(4.0)),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    return _buildRestaurantCard(snapshot.data![index]);
                  },
                );
              },
            ),
            SizedBox(height: R.hp(2.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerCarousel() {
    return SizedBox(
      height: R.hp(24.0),
      child: PageView(
        children: [
          _buildBannerItem('Today\'s Specials', 'Fresh & Hot Meals', Colors.orange.shade100),
          _buildBannerItem('Local Favorites', 'Authentic Taste', Colors.deepOrange.shade50),
        ],
      ),
    );
  }

  Widget _buildBannerItem(String title, String subtitle, Color color) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: R.wp(5.0)),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(R.wp(3.5)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -R.wp(5.0),
            bottom: -R.hp(2.0),
            child: Icon(Icons.fastfood, size: R.wp(35.0), color: Colors.white.withOpacity(0.3)),
          ),
          Padding(
            padding: EdgeInsets.all(R.wp(5.0)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: R.sp(5.5),
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: R.hp(0.8)),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: R.sp(4.0), color: AppTheme.textColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(R.wp(30.0), R.hp(5.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(R.wp(3.0)),
                    ),
                  ),
                  onPressed: () {},
                  child: Text('Order Now', style: TextStyle(fontSize: R.sp(4.0))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow() {
    return SizedBox(
      height: R.hp(4.8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: R.wp(5.0)),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          bool isSelected = selectedCategory == categories[index];
          return Padding(
            padding: EdgeInsets.only(right: R.wp(2.5)),
            child: ChoiceChip(
              label: Text(
                categories[index],
                style: TextStyle(
                  fontSize: R.sp(3.8),
                  color: isSelected ? Colors.white : AppTheme.textColor,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => setState(() => selectedCategory = categories[index]),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
          );
        },
      ),
    );
  }

  Widget _buildRestaurantCard(RestaurantModel restaurant) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RestaurantDetail(restaurant: restaurant)),
      ),
      child: Container(
        height: R.hp(26.0),
        margin: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(1.0)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(R.wp(3.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(R.wp(3.5)),
                    topRight: Radius.circular(R.wp(3.5)),
                  ),
                ),
                child: Center(
                  child: Icon(Icons.restaurant, size: R.wp(12.0), color: Colors.grey),
                ),
              ),
            ),
            // Info area
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.0)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            restaurant.shopName,
                            style: TextStyle(
                              fontSize: R.sp(4.5),
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (restaurant.isOpen)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: R.wp(2.0),
                              vertical: R.hp(0.3),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Open',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: R.sp(3.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.timer, size: R.wp(4.0), color: AppTheme.greyColor),
                        SizedBox(width: R.wp(1.0)),
                        Text('25 min', style: TextStyle(fontSize: R.sp(3.5), color: AppTheme.greyColor)),
                        SizedBox(width: R.wp(4.0)),
                        Icon(Icons.star, size: R.wp(4.0), color: Colors.orange),
                        SizedBox(width: R.wp(1.0)),
                        Text('4.5', style: TextStyle(fontSize: R.sp(3.5), color: AppTheme.greyColor)),
                        SizedBox(width: R.wp(4.0)),
                        Expanded(
                          child: Text(
                            'South Indian • Biryani',
                            style: TextStyle(fontSize: R.sp(3.5), color: AppTheme.greyColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

