import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String role; // 'customer', 'restaurant', 'agent', 'admin'
  final String town;
  final String status; // 'active', 'pending', 'rejected'
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    required this.town,
    required this.status,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String id) {
    return UserModel(
      uid: id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'customer',
      town: data['town'] ?? '',
      status: data['status'] ?? 'active',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'role': role,
      'town': town,
      'status': status,
      'createdAt': createdAt,
    };
  }
}

class RestaurantModel {
  final String id;
  final String shopName;
  final String ownerName;
  final String phone;
  final String email;
  final String town; // Location
  final String address;
  final String cuisineType;
  final String upiId; // Can be optional or used for FSSAI if repurposed
  final String fssaiNumber;
  final String status;
  final String fssaiPhotoUrl;
  final String kitchenPhotoUrl;
  final String signboardPhotoUrl;
  final String restaurantImageUrl;
  final bool isOpen;

  RestaurantModel({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.phone,
    required this.email,
    required this.town,
    required this.address,
    required this.cuisineType,
    this.upiId = '',
    required this.fssaiNumber,
    required this.status,
    this.fssaiPhotoUrl = '',
    this.kitchenPhotoUrl = '',
    this.signboardPhotoUrl = '',
    this.restaurantImageUrl = '',
    this.isOpen = false, // Default to offline
  });

  factory RestaurantModel.fromMap(Map<String, dynamic> data, String id) {
    return RestaurantModel(
      id: id,
      shopName: data['shopName'] ?? '',
      ownerName: data['ownerName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      town: data['town'] ?? '',
      address: data['address'] ?? '',
      cuisineType: data['cuisineType'] ?? '',
      upiId: data['upiId'] ?? '',
      fssaiNumber: data['fssaiNumber'] ?? '',
      status: data['status'] ?? 'pending',
      fssaiPhotoUrl: data['fssaiPhotoUrl'] ?? '',
      kitchenPhotoUrl: data['kitchenPhotoUrl'] ?? '',
      signboardPhotoUrl: data['signboardPhotoUrl'] ?? '',
      restaurantImageUrl: data['restaurantImageUrl'] ?? '',
      isOpen: data['isOpen'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shopName': shopName,
      'ownerName': ownerName,
      'phone': phone,
      'email': email,
      'town': town,
      'address': address,
      'cuisineType': cuisineType,
      'upiId': upiId,
      'fssaiNumber': fssaiNumber,
      'status': status,
      'fssaiPhotoUrl': fssaiPhotoUrl,
      'kitchenPhotoUrl': kitchenPhotoUrl,
      'signboardPhotoUrl': signboardPhotoUrl,
      'restaurantImageUrl': restaurantImageUrl,
      'isOpen': isOpen,
    };
  }
}

class OrderModel {
  final String id;
  final String customerId;
  final String restaurantId;
  final String? agentId;
  final String town;
  final List<Map<String, dynamic>> items;
  final double totalAmount;
  final String paymentMethod;
  final String landmark;
  final String status; // 'received', 'preparing', 'pickup_ready', 'delivering', 'delivered'
  final String pickupCode;
  final String deliveryOtp;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.restaurantId,
    this.agentId,
    required this.town,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.landmark,
    required this.status,
    required this.pickupCode,
    required this.deliveryOtp,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> data, String id) {
    return OrderModel(
      id: id,
      customerId: data['customerId'] ?? '',
      restaurantId: data['restaurantId'] ?? '',
      agentId: data['agentId'],
      town: data['town'] ?? '',
      items: List<Map<String, dynamic>>.from(data['items'] ?? []),
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      paymentMethod: data['paymentMethod'] ?? 'COD',
      landmark: data['landmark'] ?? '',
      status: data['status'] ?? 'received',
      pickupCode: data['pickupCode'] ?? '',
      deliveryOtp: data['deliveryOtp'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'restaurantId': restaurantId,
      'agentId': agentId,
      'town': town,
      'items': items,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'landmark': landmark,
      'status': status,
      'pickupCode': pickupCode,
      'deliveryOtp': deliveryOtp,
      'createdAt': createdAt,
    };
  }
}

class MenuItemModel {
  final String id;
  final String category;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isVeg;
  final bool isAvailable;

  MenuItemModel({
    required this.id,
    required this.category,
    required this.name,
    this.description = '',
    required this.price,
    this.imageUrl = '',
    required this.isVeg,
    this.isAvailable = true,
  });

  factory MenuItemModel.fromMap(Map<String, dynamic> data, String id) {
    return MenuItemModel(
      id: id,
      category: data['category'] ?? 'Other',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      isVeg: data['isVeg'] ?? true,
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isVeg': isVeg,
      'isAvailable': isAvailable,
    };
  }
}
