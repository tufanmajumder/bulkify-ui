import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/colors.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/responsive.dart';
import '../widgets/deliver_to_bottom_sheet.dart';
import 'pincode_serviceable_screen.dart';

class LocationPermissionScreen extends StatefulWidget {
  final ValueChanged<OutletLocation>? onLocationSelected;

  const LocationPermissionScreen({
    super.key,
    this.onLocationSelected,
  });

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _isLoading = false;

  void _handleAllowLocation() async {
    setState(() {
      _isLoading = true;
    });

    // Allow location for current session
    LocationService.setManualOverride(true);

    // Simulate quick GPS detection delay
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    const detectedLocation = OutletLocation(
      id: 'gps_current',
      name: 'Current Location',
      address: 'Salt Lake, Kolkata 700091',
      displayShort: '700091 · Salt Lake',
    );

    widget.onLocationSelected?.call(detectedLocation);
    Navigator.pop(context, detectedLocation);
  }

  void _navigateToPincodeScreen() async {
    final result = await Navigator.push<OutletLocation>(
      context,
      MaterialPageRoute(
        builder: (_) => PincodeServiceableScreen(
          initialPincode: '700091',
          onLocationSelected: (outlet) {
            widget.onLocationSelected?.call(outlet);
          },
        ),
      ),
    );

    if (result != null && mounted) {
      widget.onLocationSelected?.call(result);
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final isLandscape = Responsive.isLandscape(context);
    final isSmall = Responsive.isSmallPhone(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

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
            // Top soft pink / rose gradient glow
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 180,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFDEEEB).withOpacity(0.85),
                      const Color(0xFFFDEEEB).withOpacity(0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // Top Back Button
                  Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12, top: 4),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          size: 30,
                          color: Color(0xFF1E293B),
                        ),
                        splashRadius: 24,
                        tooltip: 'Back',
                      ),
                    ),
                  ),

                  // Scrollable Body Content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 40 : 28,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isTablet ? 460 : double.infinity,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: isSmall ? 10 : 20),

                              // Concentric Location Target Radar Illustration
                              _buildRadarIllustration(isSmall),

                              SizedBox(height: isSmall ? 24 : 32),

                              // Title
                              Text(
                                'Find your delivery area',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: isTablet ? 26 : (isSmall ? 20 : 22),
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1E293B),
                                  letterSpacing: -0.3,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Subtitle
                              Text(
                                'We use your location only to show prices, stock\nand delivery slots for your area.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: isTablet ? 14 : 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF64748B),
                                  height: 1.45,
                                ),
                              ),

                              SizedBox(height: isSmall ? 28 : 36),

                              // 3 Feature / Benefit Rows
                              _buildFeaturePoints(),

                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom Action Buttons (Pinned)
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isTablet ? 460 : double.infinity,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isTablet ? 40 : 20,
                          12,
                          isTablet ? 40 : 20,
                          bottomPadding > 0 ? bottomPadding + 12 : 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Primary: Allow location access
                            SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _handleAllowLocation,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF9E1B1B),
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      const Color(0xFF9E1B1B).withOpacity(0.7),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : const Text(
                                        'Allow location access',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Secondary: Enter pincode instead
                            SizedBox(
                              height: 52,
                              child: OutlinedButton(
                                onPressed: _navigateToPincodeScreen,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF9E1B1B),
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFF9E1B1B),
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                ),
                                child: const Text(
                                  'Enter pincode instead',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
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
          ],
        ),
      ),
    );
  }

  /// Concentric Circular Radar Graphic with Location Pin
  Widget _buildRadarIllustration(bool isSmall) {
    final outerSize = isSmall ? 180.0 : 210.0;
    final middleSize = isSmall ? 124.0 : 146.0;
    final innerSize = isSmall ? 72.0 : 84.0;
    final iconSize = isSmall ? 32.0 : 38.0;

    return Center(
      child: Container(
        width: outerSize,
        height: outerSize,
        decoration: const BoxDecoration(
          color: Color(0xFFFDF0EE),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Container(
          width: middleSize,
          height: middleSize,
          decoration: const BoxDecoration(
            color: Color(0xFFFCE3DF),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Container(
            width: innerSize,
            height: innerSize,
            decoration: const BoxDecoration(
              color: Color(0xFF9E1B1B), // Bulkify signature deep red
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x339E1B1B),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.location_on_outlined,
              size: iconSize,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// 3 Value proposition points with custom badge icons
  Widget _buildFeaturePoints() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          _buildFeatureRow(
            icon: Icons.local_offer_outlined,
            iconColor: const Color(0xFFCD463E),
            badgeColor: const Color(0xFFFDEEEB),
            title: 'Right prices for your area',
          ),
          const SizedBox(height: 18),
          _buildFeatureRow(
            icon: Icons.access_time_rounded,
            iconColor: const Color(0xFF2E7D32),
            badgeColor: const Color(0xFFE8F5E9),
            title: 'Accurate delivery slots',
          ),
          const SizedBox(height: 18),
          _buildFeatureRow(
            icon: Icons.lock_outline_rounded,
            iconColor: const Color(0xFF1976D2),
            badgeColor: const Color(0xFFEFF6FF),
            title: 'Used only while the app is open',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required Color iconColor,
    required Color badgeColor,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 16,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}

