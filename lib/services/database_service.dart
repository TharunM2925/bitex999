import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // User methods
  Future<void> createUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      var doc = await _db.collection('users').doc(uid).get().timeout(const Duration(seconds: 3));
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      if (uid == 'demo_user_123') return null; // Force registration flow for demo
    }
    return null;
  }

  // Restaurant methods
  Stream<List<RestaurantModel>> getRestaurantsByTown(String town) {
    try {
      return _db
          .collection('restaurants')
          .where('town', isEqualTo: town)
          .where('status', isEqualTo: 'active')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => RestaurantModel.fromMap(doc.data(), doc.id))
              .toList());
    } catch (e) {
      // Return empty stream on error to avoid hang
      return Stream.value([]);
    }
  }

  Future<void> registerRestaurant(RestaurantModel restaurant) async {
    await _db.collection('restaurants').doc(restaurant.id).set(restaurant.toMap());
  }

  Future<void> updateRestaurantStatus(String restaurantId, String status) async {
    await _db.collection('restaurants').doc(restaurantId).update({'status': status});
  }

  Future<void> toggleRestaurantOnlineStatus(String restaurantId, bool isOpen) async {
    await _db.collection('restaurants').doc(restaurantId).update({'isOpen': isOpen});
  }

  Stream<RestaurantModel?> getRestaurantStream(String restaurantId) {
    return _db.collection('restaurants').doc(restaurantId).snapshots().map((doc) {
      if (doc.exists) {
        return RestaurantModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  // Menu Methods
  Stream<List<MenuItemModel>> getMenuForRestaurant(String restaurantId) {
    return _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MenuItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addMenuItem(String restaurantId, MenuItemModel item) async {
    await _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .doc(item.id)
        .set(item.toMap());
  }

  Future<void> updateMenuItem(String restaurantId, String itemId, Map<String, dynamic> updates) async {
    await _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .doc(itemId)
        .update(updates);
  }

  Future<void> deleteMenuItem(String restaurantId, String itemId) async {
    await _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu')
        .doc(itemId)
        .delete();
  }

  // Order methods
  Future<String> placeOrder(OrderModel order) async {
    var doc = await _db.collection('orders').add(order.toMap());
    return doc.id;
  }

  Stream<List<OrderModel>> getOrdersForRestaurant(String restaurantId) {
    return _db
        .collection('orders')
        .where('restaurantId', isEqualTo: restaurantId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<OrderModel>> getAvailableOrders(String town) {
    return _db
        .collection('orders')
        .where('town', isEqualTo: town)
        .where('status', isEqualTo: 'pickup_ready')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateOrderStatus(String orderId, String status, {String? agentId}) async {
    Map<String, dynamic> data = {'status': status, 'updatedAt': FieldValue.serverTimestamp()};
    if (agentId != null) data['agentId'] = agentId;
    await _db.collection('orders').doc(orderId).update(data);
  }
}
