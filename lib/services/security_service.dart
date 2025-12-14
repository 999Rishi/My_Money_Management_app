import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final DatabaseService _db = DatabaseService();

  // Check if device supports biometric
  Future<bool> isBiometricAvailable() async {
    try {
      // First check if biometrics can be checked
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) {
        return false;
      }

      // Then check if there are available biometrics
      final available = await _localAuth.getAvailableBiometrics();
      // Check if fingerprint or face recognition is available
      final hasFingerprint = available.contains(BiometricType.fingerprint);
      final hasFace = available.contains(BiometricType.face);
      final hasIris = available.contains(BiometricType.iris);

      return hasFingerprint || hasFace || hasIris;
    } catch (e) {
      print('Error checking biometric availability: $e');
      return false;
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      print('Error getting available biometrics: $e');
      return [];
    }
  }

  // Authenticate with biometric
  Future<bool> authenticateWithBiometric() async {
    try {
      // Check if biometrics are available first
      final available = await isBiometricAvailable();
      if (!available) {
        print('No biometrics available');
        return false;
      }

      // Check if device has enrolled biometrics
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      if (!isDeviceSupported) {
        print('Device not supported for biometric authentication');
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access your money manager',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly:
              true, // Only allow biometric auth, not device credentials
        ),
      );
    } catch (e) {
      print('Biometric authentication error: $e');
      return false;
    }
  }

  // Set PIN
  Future<void> setPin(String pin) async {
    await _secureStorage.write(key: AppConstants.pinKey, value: pin);
  }

  // Get PIN
  Future<String?> getPin() async {
    try {
      return await _secureStorage.read(key: AppConstants.pinKey);
    } catch (e) {
      // If there's an error reading the PIN, treat it as if no PIN is set
      return null;
    }
  }

  // Verify PIN
  Future<bool> verifyPin(String pin) async {
    try {
      final storedPin = await getPin();
      return storedPin == pin;
    } catch (e) {
      // If there's an error, treat it as invalid PIN
      return false;
    }
  }

  // Check if PIN is set
  Future<bool> isPinSet() async {
    try {
      final pin = await getPin();
      return pin != null && pin.isNotEmpty;
    } catch (e) {
      // If there's an error, treat it as if no PIN is set
      return false;
    }
  }

  // Remove PIN
  Future<void> removePin() async {
    await _secureStorage.delete(key: AppConstants.pinKey);
  }

  // Enable/Disable biometric
  Future<void> setBiometricEnabled(bool enabled) async {
    await _db.setSetting(AppConstants.biometricKey, enabled);
  }

  // Check if biometric is enabled
  bool isBiometricEnabled() {
    return _db.getSetting<bool>(AppConstants.biometricKey, false);
  }

  // Main authentication method
  Future<bool> authenticate() async {
    // Check if biometric is enabled
    if (isBiometricEnabled()) {
      final biometricResult = await authenticateWithBiometric();
      if (biometricResult) return true;
    }

    // Fallback to PIN (handled in UI)
    return false;
  }

  // Hash PIN for additional security
  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Set hashed PIN
  Future<void> setSecurePin(String pin) async {
    final hashedPin = _hashPin(pin);
    await _secureStorage.write(key: AppConstants.pinKey, value: hashedPin);
  }

  // Verify hashed PIN
  Future<bool> verifySecurePin(String pin) async {
    final storedPin = await getPin();
    if (storedPin == null) return false;
    final hashedPin = _hashPin(pin);
    return storedPin == hashedPin;
  }

  // Auto-lock timer setting
  Future<void> setAutoLockDuration(int minutes) async {
    await _db.setSetting('auto_lock_duration', minutes);
  }

  int getAutoLockDuration() {
    return _db.getSetting<int>('auto_lock_duration', 5);
  }

  // Last activity tracking
  Future<void> updateLastActivity() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.setSetting('last_activity', now);
  }

  Future<bool> shouldLock() async {
    final pinSet = await isPinSet();
    if (!pinSet) return false;

    final lastActivity = _db.getSetting<int>('last_activity', 0);
    final duration = getAutoLockDuration();
    final now = DateTime.now().millisecondsSinceEpoch;
    final difference = now - lastActivity;
    final minutes = difference / 60000;

    return minutes >= duration;
  }
}
