import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'dart:math';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  String? _verificationId;
  String? _demoUid;
  String? _demoOtp; // Generated OTP for demo mode

  User? get user => _user;
  String? get uid => _isDemoMode && _demoUid != null ? _demoUid : _user?.uid;
  bool get isLoggedIn => _isDemoMode ? _demoUid != null : _user != null;

  // ── Demo mode ─────────────────────────────────────────────────────────────
  // Set to true when Firebase phone auth is not set up (e.g., no reCAPTCHA/
  // SHA-1 configured). In production, set this to false.
  static const bool _isDemoMode = true;

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  // ── Verify Phone: send OTP ─────────────────────────────────────────────────
  /// Sends OTP to the given phone number. Returns an error message or null on success.
  Future<String?> verifyPhone(
    String phone, {
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    if (_isDemoMode) {
      // Generate a random 6-digit OTP for demo
      _demoOtp = _generateDemoOtp();
      _verificationId = 'demo-verification-id-${phone}';
      debugPrint('📱 [DEMO] OTP for +91$phone is: $_demoOtp');
      onCodeSent(_verificationId!);
      return null;
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: '+91$phone',
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieval on Android — sign in immediately
          try {
            await _auth.signInWithCredential(credential);
            notifyListeners();
          } catch (e) {
            debugPrint('Auto verification error: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Phone verification failed: ${e.message}');
          onError(_mapFirebaseError(e));
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
      return null;
    } on FirebaseAuthException catch (e) {
      final msg = _mapFirebaseError(e);
      onError(msg);
      return msg;
    } catch (e) {
      final msg = 'Failed to send OTP. Check your network connection.';
      onError(msg);
      return msg;
    }
  }

  // ── Sign In with OTP ──────────────────────────────────────────────────────
  /// Returns null on success, or an error message on failure.
  Future<String?> signInWithOtp(String otp) async {
    if (otp.length != 6) return 'Enter a valid 6-digit OTP';

    if (_isDemoMode) {
      if (_verificationId == null) return 'OTP expired. Please request a new one.';
      if (_demoOtp == null || otp != _demoOtp) {
        return 'Invalid OTP. Please try again.';
      }
      // Success — extract phone from verificationId
      _demoUid = 'demo_user_${_verificationId!.split('-').last}';
      notifyListeners();
      return null;
    }

    if (_verificationId == null) return 'OTP expired. Please request a new one.';

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      await _auth.signInWithCredential(credential);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseError(e);
    } catch (e) {
      return 'Verification failed. Please try again.';
    }
  }

  // ── Resend OTP ────────────────────────────────────────────────────────────
  Future<String?> resendOtp(
    String phone, {
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
  }) async {
    _verificationId = null;
    _demoOtp = null;
    return verifyPhone(phone, onCodeSent: onCodeSent, onError: onError);
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    _demoUid = null;
    _verificationId = null;
    _demoOtp = null;
    if (!_isDemoMode) await _auth.signOut();
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _generateDemoOtp() {
    final random = Random.secure();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-verification-code':
        return 'Invalid OTP. Please try again.';
      case 'session-expired':
        return 'OTP has expired. Please request a new one.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'invalid-phone-number':
        return 'Invalid phone number. Please check and retry.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }
}
