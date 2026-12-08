import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/asset_manager.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/responsive.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final OtpChannel channel;
  final String? location;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.channel = OtpChannel.sms,
    this.location,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const int _otpLength = 4;
  static const int _initialCountdownSeconds = 30;
  static const int _maxAttempts = 3;
  static const String _validDemoOtp = '1234';

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyboardFocusNodes;

  Timer? _resendTimer;
  int _remainingSeconds = _initialCountdownSeconds;
  int _attemptsLeft = _maxAttempts;
  bool _hasError = false;
  bool _isVerifying = false;
  late OtpChannel _activeChannel;

  @override
  void initState() {
    super.initState();
    _activeChannel = widget.channel;
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (index) {
      final node = FocusNode();
      node.addListener(() {
        if (mounted) setState(() {});
      });
      return node;
    });
    _keyboardFocusNodes = List.generate(_otpLength, (_) => FocusNode());

    _startResendTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    for (final kn in _keyboardFocusNodes) {
      kn.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() {
      _remainingSeconds = _initialCountdownSeconds;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
        });
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  String get _formattedPhone {
    final digits = widget.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    if (widget.phoneNumber.trim().startsWith('+91')) {
      return widget.phoneNumber.trim();
    }
    return '+91 ${widget.phoneNumber.trim()}';
  }

  String get _otpCode => _controllers.map((c) => c.text).join();

  bool get _isOtpComplete => _otpCode.length == _otpLength;

  String get _formattedCountdown {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _onDigitChanged(int index, String value) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');

    if (_hasError) {
      setState(() {
        _hasError = false;
      });
    }

    if (digitsOnly.isEmpty) {
      _controllers[index].text = '';
      setState(() {});
      return;
    }

    // Handle pasting multiple digits across boxes
    if (digitsOnly.length > 1) {
      int cursor = index;
      for (int i = 0; i < digitsOnly.length && cursor < _otpLength; i++, cursor++) {
        _controllers[cursor].text = digitsOnly[i];
        _controllers[cursor].selection = const TextSelection.collapsed(offset: 1);
      }
      setState(() {});
      if (_isOtpComplete) {
        FocusScope.of(context).unfocus();
        _verifyOtp();
      } else if (cursor < _otpLength) {
        _focusNodes[cursor].requestFocus();
      }
      return;
    }

    // Single digit entry
    _controllers[index].text = digitsOnly;
    _controllers[index].selection = const TextSelection.collapsed(offset: 1);
    setState(() {});

    if (index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (_isOtpComplete) {
      FocusScope.of(context).unfocus();
      _verifyOtp();
    }
  }

  void _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      setState(() {
        _hasError = false;
      });
    }
  }

  void _resetForNewCode() {
    for (final c in _controllers) {
      c.clear();
    }
    setState(() {
      _hasError = false;
      _attemptsLeft = _maxAttempts;
    });
    _startResendTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  void _showFeedback(String message, {Color backgroundColor = const Color(0xFF16A34A)}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Montserrat'),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  bool get _isResendReady => _hasError || _remainingSeconds == 0;

  void _handleResend() {
    if (!_isResendReady) return;
    _resetForNewCode();
    final via = _activeChannel == OtpChannel.whatsapp ? 'WhatsApp' : 'SMS';
    _showFeedback('A new 4-digit code has been sent via $via.');
  }

  void _handleSendOnWhatsApp() {
    setState(() {
      _activeChannel = OtpChannel.whatsapp;
    });
    _resetForNewCode();
    _showFeedback('4-digit OTP sent on WhatsApp!');
  }

  void _handleCallMe() {
    _resetForNewCode();
    _showFeedback('Initiating verification call to $_formattedPhone...');
  }

  Future<void> _verifyOtp() async {
    if (!_isOtpComplete || _isVerifying || _attemptsLeft <= 0) return;

    setState(() {
      _isVerifying = true;
    });

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    if (_otpCode != _validDemoOtp) {
      _resendTimer?.cancel();
      setState(() {
        _isVerifying = false;
        _hasError = true;
        _remainingSeconds = 0;
        if (_attemptsLeft > 0) {
          _attemptsLeft--;
        }
      });
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          location: widget.location ?? '700091 · Salt Lake',
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = context.isTablet;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Subtle pinkish-red glow gradient from top (matching LoginScreen)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFFFECE9),
                      Color(0xFFFFF7F6),
                      Colors.white,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isTablet ? 500 : double.infinity,
                  ),
                  child: Column(
                    children: [
                      // Top Bar: Back Button inside subtle circular surface
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Material(
                            color: Colors.white.withOpacity(0.85),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => Navigator.pop(context),
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 18,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Scrollable body
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 22),

                              // Title
                              const Text(
                                'Verify your number',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: -0.3,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Subtitle line 1
                              const Text(
                                'We sent a 4-digit code to',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 13.5,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),

                              const SizedBox(height: 4),

                              // Phone number + Edit button
                              Row(
                                children: [
                                  Text(
                                    _formattedPhone,
                                    style: const TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: () => Navigator.pop(context),
                                    borderRadius: BorderRadius.circular(6),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.edit_outlined,
                                            size: 14,
                                            color: AppColors.primary,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Edit',
                                            style: TextStyle(
                                              fontFamily: 'Montserrat',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 28),

                              // 4-Digit OTP Boxes
                              Row(
                                children: List.generate(_otpLength, (index) {
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: index == _otpLength - 1 ? 0 : 12,
                                      ),
                                      child: _buildOtpBox(index, isTablet),
                                    ),
                                  );
                                }),
                              ),

                              const SizedBox(height: 18),

                              // Status row: Error message or Auto-reading indicator
                              if (_hasError)
                                Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFDEEEB),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.warning_amber_rounded,
                                        size: 13,
                                        color: Color(0xFFB91C1C),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _attemptsLeft > 0
                                            ? "That code isn't right. $_attemptsLeft ${_attemptsLeft == 1 ? 'attempt' : 'attempts'} left..."
                                            : 'Too many wrong tries. Login paused for 10 minutes.',
                                        style: const TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 12.5,
                                          color: Color(0xFFB91C1C),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFDEEEB),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.access_time_rounded,
                                        size: 12,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _activeChannel == OtpChannel.whatsapp
                                            ? 'Reading the code from your WhatsApp...'
                                            : 'Reading the code from your SMS...',
                                        style: const TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 12.5,
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                              const SizedBox(height: 20),

                              // Resend code / Send a new code container
                              Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  onTap: _isResendReady ? _handleResend : null,
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFE5E7EB),
                                        width: 1.1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _isResendReady
                                              ? Icons.refresh_rounded
                                              : Icons.access_time_rounded,
                                          size: 18,
                                          color: _isResendReady
                                              ? const Color(0xFFB91C1C)
                                              : const Color(0xFF64748B),
                                        ),
                                        const SizedBox(width: 10),
                                        if (!_isResendReady)
                                          Text.rich(
                                            TextSpan(
                                              text: 'Resend code in ',
                                              style: const TextStyle(
                                                fontFamily: 'Montserrat',
                                                fontSize: 13,
                                                color: Color(0xFF64748B),
                                                fontWeight: FontWeight.w500,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: _formattedCountdown,
                                                  style: const TextStyle(
                                                    color: Color(0xFF1E293B),
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        else ...[
                                          const Expanded(
                                            child: Text(
                                              'Send a new code',
                                              style: TextStyle(
                                                fontFamily: 'Montserrat',
                                                fontSize: 13.5,
                                                color: Color(0xFFB91C1C),
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const Text(
                                            'Ready',
                                            style: TextStyle(
                                              fontFamily: 'Montserrat',
                                              fontSize: 13,
                                              color: Color(0xFF15803D),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // Lockout warning banner on wrong OTP
                              if (_hasError) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3D6),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.lock_outline_rounded,
                                        size: 18,
                                        color: Color(0xFF854D0E),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'After 3 wrong tries we pause login for 10 minutes. You can still get a fresh code on WhatsApp or by a call.',
                                          style: TextStyle(
                                            fontFamily: 'Montserrat',
                                            fontSize: 12,
                                            color: Color(0xFF78350F),
                                            fontWeight: FontWeight.w500,
                                            height: 1.45,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 22),

                              // "Didn't get it?" label
                              const Text(
                                "Didn't get it?",
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Alternative channels: Send on WhatsApp & Call me
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _buildAlternativePill(
                                    onTap: _handleSendOnWhatsApp,
                                    icon: Image.asset(
                                      AppAssets.whatsappImg,
                                      width: 16,
                                      height: 16,
                                      fit: BoxFit.contain,
                                    ),
                                    label: 'Send on WhatsApp',
                                  ),
                                  _buildAlternativePill(
                                    onTap: _handleCallMe,
                                    icon: Image.asset(
                                      AppAssets.callImg,
                                      width: 16,
                                      height: 16,
                                      fit: BoxFit.contain,
                                    ),
                                    label: 'Call me',
                                  ),
                                ],
                              ),

                              if (!_hasError) ...[
                                const SizedBox(height: 20),

                                // Auto-verify helper note
                                const Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 15,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'We verify automatically once all 4 digits are in.',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 28),
                            ],
                          ),
                        ),
                      ),

                      // Bottom "Verify" Button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                        child: SizedBox(
                          width: double.infinity,
                          height: isTablet ? 54 : 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (_isOtpComplete && !_hasError && _attemptsLeft > 0)
                                  ? AppColors.darkRed
                                  : const Color(0xFFF1F5F9),
                              disabledBackgroundColor: const Color(0xFFF1F5F9),
                              foregroundColor: Colors.white,
                              disabledForegroundColor: const Color(0xFFB8C0CC),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: (_isOtpComplete && !_hasError && !_isVerifying && _attemptsLeft > 0)
                                ? _verifyOtp
                                : null,
                            child: _isVerifying
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    'Verify',
                                    style: TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: isTablet ? 16 : 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpBox(int index, bool isTablet) {
    final isFocused = _focusNodes[index].hasFocus;
    final borderColor = _hasError
        ? const Color(0xFFB91C1C)
        : (isFocused ? AppColors.primary : const Color(0xFFE5E7EB));
    final fillColor = _hasError ? const Color(0xFFFFF5F5) : Colors.white;
    final textColor = _hasError ? const Color(0xFFB91C1C) : const Color(0xFF1E293B);

    return KeyboardListener(
      focusNode: _keyboardFocusNodes[index],
      onKeyEvent: (event) => _handleKeyEvent(index, event),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: isTablet ? 70 : 62,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: (_hasError || isFocused) ? 1.5 : 1.1,
          ),
          boxShadow: isFocused && !_hasError
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          enabled: _attemptsLeft > 0,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          cursorColor: AppColors.primary,
          cursorWidth: 1.8,
          cursorHeight: 24,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (value) => _onDigitChanged(index, value),
          decoration: const InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            counterText: '',
            filled: false,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  Widget _buildAlternativePill({
    required VoidCallback onTap,
    required Widget icon,
    required String label,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
