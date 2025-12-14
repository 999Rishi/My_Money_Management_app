import 'package:flutter/material.dart';
import '../services/security_service.dart';
import '../config/theme.dart';

class PinScreen extends StatefulWidget {
  final bool isSetup;
  final VoidCallback? onSuccess;

  const PinScreen({super.key, this.isSetup = false, this.onSuccess});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final SecurityService _securityService = SecurityService();
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  bool _isError = false;
  String _errorMessage = '';
  bool _biometricAvailable = false;
  bool _isBiometricAuthenticating = false;

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
    // Auto-trigger biometric on load if enabled
    if (!widget.isSetup) {
      // Give a bit more time for biometric check to complete
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_biometricAvailable) {
          _tryBiometricAuth();
        }
      });
    }
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final available = await _securityService.isBiometricAvailable();
      if (mounted) {
        setState(() {
          _biometricAvailable = available;
        });

        // If biometric becomes available, try to authenticate automatically
        if (available && !widget.isSetup) {
          _tryBiometricAuth();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _biometricAvailable = false;
        });
      }
    }
  }

  Future<void> _tryBiometricAuth() async {
    if (widget.isSetup) return;
    if (!_biometricAvailable) return;

    setState(() {
      _isBiometricAuthenticating = true;
    });

    try {
      // Always try to authenticate with biometric
      final authenticated = await _securityService.authenticateWithBiometric();
      if (authenticated && mounted) {
        // If successful, enable biometric for future use if not already enabled
        if (!_securityService.isBiometricEnabled()) {
          await _securityService.setBiometricEnabled(true);
        }
        widget.onSuccess?.call();
      } else if (!authenticated && mounted) {
        // Show a more detailed message to the user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Biometric authentication failed. Make sure your fingerprint is registered in device settings.',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Biometric authentication error: ${e.toString()}. Please try again or use PIN.',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBiometricAuthenticating = false;
        });
      }
    }
  }

  void _onNumberPressed(String number) {
    setState(() {
      _isError = false;
      _errorMessage = '';

      if (_isConfirming) {
        if (_confirmPin.length < 6) {
          _confirmPin += number;
          if (_confirmPin.length == 6) {
            // Small delay for visual feedback
            Future.delayed(const Duration(milliseconds: 100), () {
              _verifyPin();
            });
          }
        }
      } else {
        if (_pin.length < 6) {
          _pin += number;
          if (_pin.length == 6) {
            if (widget.isSetup) {
              // Small delay for visual feedback
              Future.delayed(const Duration(milliseconds: 100), () {
                _startConfirmation();
              });
            } else {
              // Small delay for visual feedback
              Future.delayed(const Duration(milliseconds: 100), () {
                _verifyPin();
              });
            }
          }
        }
      }
    });
  }

  void _onBackspace() {
    setState(() {
      _isError = false;
      _errorMessage = '';

      if (_isConfirming) {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        }
      } else {
        if (_pin.isNotEmpty) {
          _pin = _pin.substring(0, _pin.length - 1);
        }
      }
    });
  }

  void _startConfirmation() {
    setState(() {
      _isConfirming = true;
    });
  }

  Future<void> _verifyPin() async {
    if (widget.isSetup) {
      if (_pin == _confirmPin && _pin.length >= 4) {
        try {
          await _securityService.setPin(_pin);
          if (mounted) {
            widget.onSuccess?.call();
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _isError = true;
              _errorMessage = 'Error saving PIN. Please try again.';
            });
          }
        }
      } else {
        setState(() {
          _isError = true;
          _errorMessage = 'PINs do not match. Try again.';
          _pin = '';
          _confirmPin = '';
          _isConfirming = false;
        });
      }
    } else {
      try {
        final isValid = await _securityService.verifyPin(_pin);
        if (isValid && mounted) {
          widget.onSuccess?.call();
        } else if (mounted) {
          setState(() {
            _isError = true;
            _errorMessage = 'Incorrect PIN. Try again.';
            _pin = '';
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isError = true;
            _errorMessage = 'Error verifying PIN. Please try again.';
            _pin = '';
          });
        }
      }
    }
  }

  Future<void> _resetPinData() async {
    try {
      await _securityService.removePin();
      // Also disable biometric since it's tied to PIN
      await _securityService.setBiometricEnabled(false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN data has been reset'),
            backgroundColor: Colors.green,
          ),
        );

        // Close the PIN screen and go to home
        widget.onSuccess?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error resetting PIN data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  48,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: AppTheme.lightPrimary,
                ),
                const SizedBox(height: 32),
                Text(
                  widget.isSetup
                      ? (_isConfirming ? 'Confirm PIN' : 'Set Your PIN')
                      : 'Enter PIN',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.isSetup
                      ? (_isConfirming
                            ? 'Re-enter your PIN to confirm'
                            : 'Create a PIN to secure your app')
                      : 'Enter your PIN to continue',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                _buildPinDots(),
                if (_isError) const SizedBox(height: 16),
                if (_isError)
                  Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                if (!_isError) const SizedBox(height: 16),
                const SizedBox(height: 32),
                _buildNumberPad(),
                const SizedBox(height: 24),
                if (!widget.isSetup && _biometricAvailable)
                  Column(
                    children: [
                      Text(
                        'or use',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isBiometricAuthenticating
                              ? AppTheme.lightPrimary.withValues(alpha: 0.1)
                              : Colors.transparent,
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.fingerprint,
                            size: 56,
                            color: _isBiometricAuthenticating
                                ? AppTheme.lightPrimary.withValues(alpha: 0.5)
                                : AppTheme.lightPrimary,
                          ),
                          onPressed: _isBiometricAuthenticating
                              ? null
                              : _tryBiometricAuth,
                          tooltip: 'Use fingerprint',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isBiometricAuthenticating
                            ? 'Authenticating...'
                            : 'Tap to use fingerprint',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                // Show a manual trigger if biometric is available but not detected initially
                if (!widget.isSetup && !_biometricAvailable)
                  Column(
                    children: [
                      TextButton(
                        onPressed: _checkBiometricAvailability,
                        child: const Text('Check for Biometric'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to check if biometric is available',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Make sure fingerprint is registered in your device settings',
                        style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                // Add a reset button for PIN issues
                if (!widget.isSetup)
                  Column(
                    children: [
                      TextButton(
                        onPressed: _resetPinData,
                        child: const Text(
                          'Reset PIN Data',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap if you are having PIN issues',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                if (widget.isSetup || (!_biometricAvailable && !widget.isSetup))
                  const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPinDots() {
    final currentPin = _isConfirming ? _confirmPin : _pin;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        6,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < currentPin.length
                ? AppTheme.lightPrimary
                : Colors.grey[300],
            border: Border.all(
              color: _isError
                  ? Colors.red
                  : (index < currentPin.length
                        ? AppTheme.lightPrimary
                        : Colors.grey[400]!),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    return Column(
      children: [
        for (int i = 0; i < 3; i++)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int j = 1; j <= 3; j++) _buildNumberButton('${i * 3 + j}'),
            ],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildNumberButton('0'),
            Container(width: 80), // Spacer for empty center button
            IconButton(
              icon: const Icon(Icons.backspace, size: 32),
              onPressed: _onBackspace,
              color: AppTheme.lightPrimary,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 80, minHeight: 80),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNumberButton(String number) {
    return IconButton(
      icon: Text(
        number,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      onPressed: () => _onNumberPressed(number),
      color: AppTheme.lightPrimary,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 80, minHeight: 80),
    );
  }
}
