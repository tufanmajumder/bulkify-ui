import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/asset_manager.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/responsive.dart';
import 'otp_verification_screen.dart';

enum OtpChannel { sms, whatsapp }

class LoginScreen extends StatefulWidget {
  final String? initialPhone;
  final String? location;

  const LoginScreen({
    super.key,
    this.initialPhone,
    this.location,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _phoneController;
  OtpChannel _selectedChannel = OtpChannel.sms;
  bool _isValidNumber = true;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(
      text: widget.initialPhone ?? '98300 12345',
    );
    _validateNumber(_phoneController.text);
    _phoneController.addListener(_onPhoneChanged);
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    super.dispose();
  }

  void _onPhoneChanged() {
    final rawDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    _validateNumber(rawDigits);
  }

  void _validateNumber(String rawDigits) {
    final cleanDigits = rawDigits.replaceAll(RegExp(r'\D'), '');
    final valid = cleanDigits.length == 10;
    if (valid != _isValidNumber) {
      setState(() {
        _isValidNumber = valid;
      });
    }
  }

  void _selectSimNumber(String number) {
    setState(() {
      _phoneController.text = number;
    });
  }

  void _handleGetOtp() {
    final rawDigits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (rawDigits.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please enter a valid 10-digit mobile number',
            style: TextStyle(fontFamily: 'Montserrat'),
          ),
          backgroundColor: AppColors.darkRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(
          phoneNumber: _phoneController.text.trim(),
          channel: _selectedChannel,
          location: widget.location,
        ),
      ),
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
            // Subtle pinkish-red glow gradient from top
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
                      // Top Bar: Back Button
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20,
                              color: Color(0xFF212529),
                            ),
                            splashRadius: 22,
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),

                      // Scrollable form area
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),

                              // Bulkify Logo
                              Image.asset(
                                AppAssets.bulkifyLogo,
                                height: 48,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Text(
                                  'Bulkify',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF8F0F0A),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              // Header Title
                              const Text(
                                'Login or sign up',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: -0.3,
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Subtitle
                              const Text(
                                "Enter your mobile number. New here? We'll set you up in a minute.",
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 13.5,
                                  color: Color(0xFF64748B),
                                  height: 1.45,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),

                              const SizedBox(height: 28),

                              // Mobile Number Input Field (Red border container)
                              Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFF8F0F0A),
                                    width: 1.6,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF8F0F0A).withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  children: [
                                    // Country Code
                                    const Text(
                                      '+91',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),

                                    // Subtle Divider
                                    Container(
                                      height: 24,
                                      width: 1,
                                      margin: const EdgeInsets.symmetric(horizontal: 12),
                                      color: const Color(0xFFE2E8F0),
                                    ),

                                    // Phone Number TextField
                                    Expanded(
                                      child: TextField(
                                        controller: _phoneController,
                                        keyboardType: TextInputType.phone,
                                        style: const TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1E293B),
                                          letterSpacing: 0.5,
                                        ),
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9 ]'),
                                          ),
                                          LengthLimitingTextInputFormatter(12),
                                        ],
                                        decoration: const InputDecoration(
                                          hintText: 'Mobile number',
                                          hintStyle: TextStyle(
                                            fontFamily: 'Montserrat',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF94A3B8),
                                            letterSpacing: 0,
                                          ),
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          filled: false,
                                        ),
                                      ),
                                    ),

                                    // Green Checkmark when valid
                                    if (_isValidNumber)
                                      Container(
                                        width: 22,
                                        height: 22,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF10B981),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Quick Fill Card: "Continue with +91 98300 12345"
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _selectSimNumber('98300 12345'),
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDEEEB),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Row(
                                      children: [
                                        // SIM / Phone icon
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: const Color(0xFFCD463E),
                                              width: 1.2,
                                            ),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Icon(
                                            Icons.phone_iphone_rounded,
                                            size: 13,
                                            color: Color(0xFF8F0F0A),
                                          ),
                                        ),

                                        const SizedBox(width: 10),

                                        // Continue text
                                        const Expanded(
                                          child: Text(
                                            'Continue with +91 98300 12345',
                                            style: TextStyle(
                                              fontFamily: 'Montserrat',
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF8F0F0A),
                                            ),
                                          ),
                                        ),

                                        // SIM 1 badge
                                        const Text(
                                          'SIM 1',
                                          style: TextStyle(
                                            fontFamily: 'Montserrat',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF94A3B8),
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              // "Get your OTP on" Section
                              const Text(
                                'Get your OTP on',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Segmented toggle pill (SMS / WhatsApp)
                              Container(
                                height: 48,
                                padding: const EdgeInsets.all(3.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(26),
                                ),
                                child: Row(
                                  children: [
                                    // SMS Option
                                    Expanded(
                                      child: _buildChannelOption(
                                        channel: OtpChannel.sms,
                                        assetPath: AppAssets.callImg,
                                        label: 'SMS',
                                        isSelected: _selectedChannel == OtpChannel.sms,
                                      ),
                                    ),

                                    // WhatsApp Option
                                    Expanded(
                                      child: _buildChannelOption(
                                        channel: OtpChannel.whatsapp,
                                        assetPath: AppAssets.whatsappImg,
                                        label: 'WhatsApp',
                                        isSelected: _selectedChannel == OtpChannel.whatsapp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 26),

                              // Terms and Condition & Privacy Policy notice
                              Center(
                                child: Text.rich(
                                  TextSpan(
                                    text: 'By continuing you agree to our ',
                                    style: const TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: 11.5,
                                      color: Color(0xFF8E959E),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Terms of Condition',
                                        style: const TextStyle(
                                          color: Color(0xFF8F0F0A),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const TextSpan(text: ' &\n'),
                                      TextSpan(
                                        text: 'Privacy Policy.',
                                        style: const TextStyle(
                                          color: Color(0xFF8F0F0A),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),

                      // Bottom "Get OTP" Button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                        child: SizedBox(
                          width: double.infinity,
                          height: isTablet ? 54 : 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8F0F0A),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _handleGetOtp,
                            child: Text(
                              'Get OTP',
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

  Widget _buildChannelOption({
    required OtpChannel channel,
    required String assetPath,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedChannel = channel;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                assetPath,
                width: 16,
                height: 16,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
