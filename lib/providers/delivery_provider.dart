import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'dart:typed_data';
import 'dart:io' as io;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────────────────────

/// Delivery step enum for the 4-stage active delivery flow.
enum DeliveryStep { goToRestaurant, pickupOrder, navigateToCustomer, delivered }

enum KYCStatus { notSubmitted, pending, approved, rejected }

/// A mock delivery order.
class DeliveryOrder {
  final String id;
  final String restaurantName;
  final String restaurantAddress;
  final String customerName;
  final String customerAddress;
  final String items;
  final double earnings;
  final String distance;
  final double lat; // mock pickup lat
  final double lng; // mock pickup lng

  const DeliveryOrder({
    required this.id,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.customerName,
    required this.customerAddress,
    required this.items,
    required this.earnings,
    required this.distance,
    this.lat = 12.3,
    this.lng = 76.1,
  });
}

/// Daily earnings record.
class EarningsRecord {
  final String day;
  final double amount;
  final int deliveries;
  const EarningsRecord({required this.day, required this.amount, required this.deliveries});
}

// ─────────────────────────────────────────────────────────────────────────────
// MOCK DATA
// ─────────────────────────────────────────────────────────────────────────────
const List<DeliveryOrder> _mockOrders = [
  DeliveryOrder(
    id: '#B-1042',
    restaurantName: 'Hotel Annapurna',
    restaurantAddress: 'Sandalwood Road, KR Nagar',
    customerName: 'Raju Suresh',
    customerAddress: 'Near Bus Stand, KR Nagar – 571602',
    items: 'Masala Dosa × 2, Filter Coffee × 1',
    earnings: 32,
    distance: '1.4 km',
  ),
  DeliveryOrder(
    id: '#B-1041',
    restaurantName: 'Udupi Upahara',
    restaurantAddress: 'Station Circle, KR Nagar',
    customerName: 'Priya Kumari',
    customerAddress: 'Police Quarters, KR Nagar – 571602',
    items: 'Idli × 4, Vada × 2, Sambar',
    earnings: 28,
    distance: '0.8 km',
  ),
  DeliveryOrder(
    id: '#B-1040',
    restaurantName: 'Sri Ram Tiffin Centre',
    restaurantAddress: 'Main Road, KR Nagar',
    customerName: 'Kavitha M.',
    customerAddress: 'HP Bunk Area, Hunsur Road',
    items: 'Paratha × 3, Curd × 1',
    earnings: 35,
    distance: '2.1 km',
  ),
  DeliveryOrder(
    id: '#B-1039',
    restaurantName: 'Kaveri Fast Food',
    restaurantAddress: 'Market Area, KR Nagar',
    customerName: 'Mahesh B.',
    customerAddress: 'Govt School Gate, KR Nagar',
    items: 'Chicken Biryani × 1, Raita × 1',
    earnings: 40,
    distance: '1.7 km',
  ),
  DeliveryOrder(
    id: '#B-1038',
    restaurantName: 'Hotel Mysore Palace',
    restaurantAddress: 'Temple Street, KR Nagar',
    customerName: 'Suma R.',
    customerAddress: 'Hosanna Church Road, KR Nagar',
    items: 'Thali × 2',
    earnings: 45,
    distance: '2.6 km',
  ),
];

const List<EarningsRecord> _weeklyData = [
  EarningsRecord(day: 'Mon', amount: 180, deliveries: 6),
  EarningsRecord(day: 'Tue', amount: 320, deliveries: 11),
  EarningsRecord(day: 'Wed', amount: 150, deliveries: 5),
  EarningsRecord(day: 'Thu', amount: 420, deliveries: 14),
  EarningsRecord(day: 'Fri', amount: 280, deliveries: 9),
  EarningsRecord(day: 'Sat', amount: 510, deliveries: 17),
  EarningsRecord(day: 'Sun', amount: 245, deliveries: 8),
];

// ─────────────────────────────────────────────────────────────────────────────
// DELIVERY PROVIDER
// ─────────────────────────────────────────────────────────────────────────────
class DeliveryProvider extends ChangeNotifier {
  // ── User Identity ─────────────────────────────────────
  String _currentPhone = '';
  String get currentPhone => _currentPhone;

  // ── KYC Status ────────────────────────────────────────
  KYCStatus _kycStatus = KYCStatus.notSubmitted;
  KYCStatus get kycStatus => _kycStatus;

  int _currentKycStep = 0;
  int get currentKycStep => _currentKycStep;

  void nextKycStep() {
    if (_currentKycStep < 2) {
      _currentKycStep++;
      notifyListeners();
    }
  }

  void prevKycStep() {
    if (_currentKycStep > 0) {
      _currentKycStep--;
      notifyListeners();
    }
  }

  // ── Per-User Initialization ──────────────────────────
  Future<void> initForUser(String phone) async {
    if (_currentPhone == phone) return;
    _currentPhone = phone;
    _currentKycStep = 0;
    
    // Clear current controllers before loading new data
    nameController.clear();
    phoneController.clear();
    emailController.clear();
    idNumberController.clear();
    licenseNumberController.clear();
    vehicleNumberController.clear();
    profilePhoto = null;
    aadhaarImage = null;
    licenseImage = null;

    await _loadKYCData();
    notifyListeners();
  }

  // ── KYC Form Data (using controllers for stability) ──
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final idNumberController = TextEditingController();
  final licenseNumberController = TextEditingController();
  String vehicleType = 'Bike';
  final vehicleNumberController = TextEditingController();

  void setVehicleType(String type) {
    vehicleType = type;
    notifyListeners();
  }

  // ── Uploaded Images (Uint8List for Web/Mobile compatibility) ──
  Uint8List? profilePhoto;
  Uint8List? aadhaarImage;
  Uint8List? licenseImage;

  // ── Persistence ──────────────────────────────────────
  DeliveryProvider() {
    // Initial load will be done via initForUser
  }

  Future<void> _loadKYCData() async {
    if (_currentPhone.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    
    // Load Status
    final statusStr = prefs.getString('kyc_status_$_currentPhone');
    _kycStatus = statusStr != null 
        ? KYCStatus.values.firstWhere((e) => e.name == statusStr, orElse: () => KYCStatus.notSubmitted)
        : KYCStatus.notSubmitted;

    // Load Form Data
    nameController.text = prefs.getString('kyc_name_$_currentPhone') ?? '';
    phoneController.text = prefs.getString('kyc_phone_$_currentPhone') ?? _currentPhone;
    emailController.text = prefs.getString('kyc_email_$_currentPhone') ?? '';
    idNumberController.text = prefs.getString('kyc_id_$_currentPhone') ?? '';
    licenseNumberController.text = prefs.getString('kyc_license_$_currentPhone') ?? '';
    vehicleNumberController.text = prefs.getString('kyc_vnum_$_currentPhone') ?? '';
    vehicleType = prefs.getString('kyc_vtype_$_currentPhone') ?? 'Bike';
  }

  Future<void> _saveKYCStatus(KYCStatus status) async {
    if (_currentPhone.isEmpty) return;
    _kycStatus = status;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('kyc_status_$_currentPhone', status.name);
    notifyListeners();
  }

  Future<void> _saveAllKYCData() async {
    if (_currentPhone.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('kyc_name_$_currentPhone', nameController.text);
    await prefs.setString('kyc_phone_$_currentPhone', phoneController.text);
    await prefs.setString('kyc_email_$_currentPhone', emailController.text);
    await prefs.setString('kyc_id_$_currentPhone', idNumberController.text);
    await prefs.setString('kyc_license_$_currentPhone', licenseNumberController.text);
    await prefs.setString('kyc_vnum_$_currentPhone', vehicleNumberController.text);
    await prefs.setString('kyc_vtype_$_currentPhone', vehicleType);
  }

  // ── KYC Actions ──────────────────────────────────────
  Future<void> submitKYC() async {
    await _saveAllKYCData();
    await _saveKYCStatus(KYCStatus.pending);
    
    // Mock Backend: Auto-approve after 10 seconds
    Future.delayed(const Duration(seconds: 10), () async {
      if (_kycStatus == KYCStatus.pending) {
        await _saveKYCStatus(KYCStatus.approved);
      }
    });
  }

  void resetKYC() async {
    await _saveKYCStatus(KYCStatus.notSubmitted);
    _currentKycStep = 0;
    nameController.clear();
    phoneController.clear();
    emailController.clear();
    idNumberController.clear();
    licenseNumberController.clear();
    vehicleNumberController.clear();
    profilePhoto = null;
    aadhaarImage = null;
    licenseImage = null;
    notifyListeners();
  }

  // ── Image Pickers (file_picker) ──────────────────────
  Future<void> pickImage(String type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.bytes != null) {
      final bytes = result.files.single.bytes!;
      if (type == 'profile') profilePhoto = bytes;
      if (type == 'aadhaar') aadhaarImage = bytes;
      if (type == 'license') licenseImage = bytes;
      notifyListeners();
    } else if (result != null && result.files.single.path != null) {
      // For mobile if bytes are null, we might need to read the file
      // But file_picker usually provides bytes on web and path on mobile.
      // To be safe and unified, we can read bytes from path if bytes is null.
      // However, on Web, path is always null.
      // Let's use a helper to get bytes.
      final bytes = await _getBytes(result.files.single);
      if (type == 'profile') profilePhoto = bytes;
      if (type == 'aadhaar') aadhaarImage = bytes;
      if (type == 'license') licenseImage = bytes;
      notifyListeners();
    }
  }

  Future<Uint8List?> _getBytes(PlatformFile file) async {
    if (file.bytes != null) return file.bytes;
    if (kIsWeb) return null;
    // For mobile
    try {
      final ioFile = io.File(file.path!);
      return await ioFile.readAsBytes();
    } catch (e) {
      debugPrint("Error reading file: $e");
      return null;
    }
  }

  // ── Status ────────────────────────────────────────────
  bool _isOnline = false;
  bool get isOnline => _isOnline;

  // ── Available orders ──────────────────────────────────
  final List<DeliveryOrder> _availableOrders = List.from(_mockOrders);
  List<DeliveryOrder> get availableOrders => List.unmodifiable(_availableOrders);

  // ── Active order ──────────────────────────────────────
  DeliveryOrder? _activeOrder;
  DeliveryOrder? get activeOrder => _activeOrder;

  // ── Delivery step tracking ────────────────────────────
  DeliveryStep _currentStep = DeliveryStep.goToRestaurant;
  DeliveryStep get currentStep => _currentStep;
  bool get hasActiveOrder => _activeOrder != null;

  // ── Earnings ──────────────────────────────────────────
  double _todayEarnings = 245.0;
  int _todayDeliveries = 8;
  List<EarningsRecord> get weeklyData => _weeklyData;
  double get todayEarnings => _todayEarnings;
  int get todayDeliveries => _todayDeliveries;
  double get weeklyTotal => _weeklyData.fold(0, (s, r) => s + r.amount);

  // ── Timer ─────────────────────────────────────────────
  Timer? _deliveryTimer;
  int _timerSeconds = 0;
  int get timerSeconds => _timerSeconds;

  // ── Notifications ─────────────────────────────────────
  final List<String> _notifications = [];
  List<String> get notifications => List.unmodifiable(_notifications);

  // ── Toggle online/offline ─────────────────────────────
  void toggleOnline() {
    _isOnline = !_isOnline;
    if (_isOnline) {
      _addNotification('You are now Online — ready to receive orders!');
    } else {
      _addNotification('You are now Offline');
    }
    notifyListeners();
  }

  // ── Accept order ──────────────────────────────────────
  void acceptOrder(DeliveryOrder order) {
    _activeOrder = order;
    _availableOrders.remove(order);
    _currentStep = DeliveryStep.goToRestaurant;
    _startTimer();
    _addNotification('Order ${order.id} accepted! Head to ${order.restaurantName}');
    notifyListeners();
  }

  // ── Reject order ──────────────────────────────────────
  void rejectOrder(DeliveryOrder order) {
    _availableOrders.remove(order);
    _addNotification('Order ${order.id} rejected');
    notifyListeners();
  }

  // ── Advance delivery step ─────────────────────────────
  void advanceStep() {
    if (_activeOrder == null) return;
    switch (_currentStep) {
      case DeliveryStep.goToRestaurant:
        _currentStep = DeliveryStep.pickupOrder;
        _addNotification('Arrived at ${_activeOrder!.restaurantName}');
        break;
      case DeliveryStep.pickupOrder:
        _currentStep = DeliveryStep.navigateToCustomer;
        _addNotification('Order picked up! Heading to customer');
        break;
      case DeliveryStep.navigateToCustomer:
        _currentStep = DeliveryStep.delivered;
        _addNotification('Arrived at customer location');
        break;
      case DeliveryStep.delivered:
        _completeDelivery();
        return;
    }
    notifyListeners();
  }

  // ── Complete delivery ─────────────────────────────────
  void _completeDelivery() {
    if (_activeOrder == null) return;
    _todayEarnings += _activeOrder!.earnings;
    _todayDeliveries += 1;
    _addNotification('🎉 Delivery complete! ₹${_activeOrder!.earnings.toStringAsFixed(0)} earned');
    _stopTimer();
    _activeOrder = null;
    _currentStep = DeliveryStep.goToRestaurant;
    notifyListeners();
  }

  // ── Timer helpers ─────────────────────────────────────
  void _startTimer() {
    _timerSeconds = 0;
    _deliveryTimer?.cancel();
    _deliveryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _timerSeconds++;
      notifyListeners();
    });
  }

  void _stopTimer() {
    _deliveryTimer?.cancel();
    _timerSeconds = 0;
  }

  // ── Notifications ─────────────────────────────────────
  void _addNotification(String msg) {
    _notifications.insert(0, msg);
    if (_notifications.length > 10) _notifications.removeLast();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _deliveryTimer?.cancel();
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    idNumberController.dispose();
    licenseNumberController.dispose();
    vehicleNumberController.dispose();
    super.dispose();
  }

  // ── Step helpers (for UI) ─────────────────────────────
  String get stepLabel {
    switch (_currentStep) {
      case DeliveryStep.goToRestaurant:
        return 'Go to Restaurant';
      case DeliveryStep.pickupOrder:
        return 'Pick Up Order';
      case DeliveryStep.navigateToCustomer:
        return 'Navigate to Customer';
      case DeliveryStep.delivered:
        return 'Mark as Delivered';
    }
  }

  String get nextStepButtonLabel {
    switch (_currentStep) {
      case DeliveryStep.goToRestaurant:
        return 'Arrived at Restaurant';
      case DeliveryStep.pickupOrder:
        return 'Order Picked Up';
      case DeliveryStep.navigateToCustomer:
        return 'Arrived at Customer';
      case DeliveryStep.delivered:
        return 'Confirm Delivery ✓';
    }
  }

  IconData get stepIcon {
    switch (_currentStep) {
      case DeliveryStep.goToRestaurant:
        return Icons.directions_bike;
      case DeliveryStep.pickupOrder:
        return Icons.takeout_dining;
      case DeliveryStep.navigateToCustomer:
        return Icons.navigation;
      case DeliveryStep.delivered:
        return Icons.check_circle;
    }
  }

  int get stepIndex => DeliveryStep.values.indexOf(_currentStep);

  String get formattedTimer {
    final m = (_timerSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_timerSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
