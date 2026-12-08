import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/responsive.dart';
import '../widgets/deliver_to_bottom_sheet.dart';

class PincodeData {
  final String pincode;
  final String area;
  final String cityState;
  final bool isServiceable;
  final List<String> slots;
  final String minOrderText;

  const PincodeData({
    required this.pincode,
    required this.area,
    required this.cityState,
    this.isServiceable = true,
    this.slots = const ['Tomorrow 6–8', '8–10', 'Dry goods · 2 days'],
    this.minOrderText = 'Minimum order ₹500 · No delivery charge',
  });
}

class PincodeServiceableScreen extends StatefulWidget {
  final String initialPincode;
  final ValueChanged<OutletLocation>? onLocationSelected;

  const PincodeServiceableScreen({
    super.key,
    this.initialPincode = '700091',
    this.onLocationSelected,
  });

  @override
  State<PincodeServiceableScreen> createState() =>
      _PincodeServiceableScreenState();
}

class _PincodeServiceableScreenState extends State<PincodeServiceableScreen> {
  late final TextEditingController _controller;
  late final TextEditingController _phoneController;
  int _selectedSlotIndex = 0;

  static const Map<String, PincodeData> _knownPincodes = {
    '700091': PincodeData(
      pincode: '700091',
      area: 'Salt Lake City, Kolkata',
      cityState: 'West Bengal · 700091',
      isServiceable: true,
    ),
    '700016': PincodeData(
      pincode: '700016',
      area: 'Park Street, Kolkata',
      cityState: 'West Bengal · 700016',
      isServiceable: true,
    ),
    '700054': PincodeData(
      pincode: '700054',
      area: 'Salt Lake Sector V, Kolkata',
      cityState: 'West Bengal · 700054',
      isServiceable: true,
    ),
    '741101': PincodeData(
      pincode: '741101',
      area: 'Krishnanagar',
      cityState: 'West Bengal · 741101',
      isServiceable: false,
    ),
  };

  late PincodeData _currentData;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialPincode);
    _phoneController = TextEditingController(text: '+91 98300 12345');
    _currentData = _getPincodeData(widget.initialPincode);
  }

  @override
  void dispose() {
    _controller.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  PincodeData _getPincodeData(String pin) {
    if (_knownPincodes.containsKey(pin)) {
      return _knownPincodes[pin]!;
    }
    if (pin == '741101') {
      return const PincodeData(
        pincode: '741101',
        area: 'Krishnanagar',
        cityState: 'West Bengal · 741101',
        isServiceable: false,
      );
    }
    return PincodeData(
      pincode: pin,
      area: 'Area $pin, Kolkata',
      cityState: 'West Bengal · $pin',
      isServiceable: true,
    );
  }

  void _onPincodeChanged(String value) {
    final clean = value.trim();
    if (clean.length == 6) {
      setState(() {
        _currentData = _getPincodeData(clean);
      });
    } else {
      setState(() {});
    }
  }

  void _selectRecent(String pin) {
    _controller.text = pin;
    setState(() {
      _currentData = _getPincodeData(pin);
    });
  }

  void _useThisLocation() {
    final slot = _currentData.slots[_selectedSlotIndex];
    final outlet = OutletLocation(
      id: 'pin_${_currentData.pincode}',
      name: _currentData.area,
      address: '${_currentData.area}, ${_currentData.cityState}',
      nextSlot: 'Next slot: $slot',
      displayShort: '${_currentData.pincode} · ${_currentData.area.split(',').first.trim()}',
    );

    widget.onLocationSelected?.call(outlet);
    // Pop back through navigation
    Navigator.pop(context, outlet);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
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
            // Top soft pink gradient glow
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 160,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFDEEEB).withOpacity(0.7),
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
                  const SizedBox(height: 8),

                  // Top Bar: Back Button & Pincode Search Pill
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            size: 28,
                            color: Color(0xFF1E293B),
                          ),
                          splashRadius: 22,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Back',
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFCD463E),
                                width: 1.5,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_rounded,
                                  color: Color(0xFFCD463E),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    keyboardType: TextInputType.number,
                                    maxLength: 6,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: _onPincodeChanged,
                                    style: const TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                    ),
                                    decoration: const InputDecoration(
                                      hintText: 'Enter 6-digit pincode',
                                      hintStyle: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      counterText: '',
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                                if (!_currentData.isServiceable &&
                                    _controller.text.trim() == _currentData.pincode)
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFDEEEB),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.warning_amber_rounded,
                                      size: 16,
                                      color: Color(0xFFCD463E),
                                    ),
                                  )
                                else if (_controller.text.isNotEmpty)
                                  InkWell(
                                    onTap: () {
                                      _controller.clear();
                                      setState(() {});
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Scrollable Body Content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        bottomPadding + 16,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isTablet ? 480 : double.infinity,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!_currentData.isServiceable) ...[
                                // 1. Unserviceable Card
                                _buildUnserviceableCard(),

                                const SizedBox(height: 18),

                                // 2. "Browse rates anyway" Outlined Button
                                _buildBrowseRatesAnywayButton(),

                                const SizedBox(height: 14),

                                // 3. Info Caption
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 14,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'You can look, but ordering needs a served pincode.',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w400,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                // 1. Serviceable Pincode Card
                                _buildServiceableCard(),

                                const SizedBox(height: 16),

                                // 2. "Use this location" Button
                                SizedBox(
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: _useThisLocation,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF9E1B1B),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(26),
                                      ),
                                    ),
                                    child: const Text(
                                      'Use this location',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 28),

                                // 3. RECENT Section Header
                                const Text(
                                  'RECENT',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 10),

                                // Recent items
                                _buildRecentItem(
                                  pincode: '700016',
                                  area: 'Park Street',
                                ),
                                const Divider(
                                  color: Color(0xFFF1F5F9),
                                  height: 1,
                                  thickness: 1,
                                ),
                                _buildRecentItem(
                                  pincode: '700054',
                                  area: 'Salt Lake Sector V',
                                ),
                              ],
                            ],
                          ),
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

  /// The Serviceable Details Card
  Widget _buildServiceableCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Location Pin Icon & Titles
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFFDEEEB),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFFCD463E),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentData.area,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currentData.cityState,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // "Delivering to this pincode" Green Pill Banner
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: const [
                Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF16A34A),
                  size: 18,
                ),
                SizedBox(width: 8),
                Text(
                  'Delivering to this pincode',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF166534),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Delivery Slots Label
          const Text(
            'Delivery slots',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),

          // Slot Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_currentData.slots.length, (index) {
                final isSelected = _selectedSlotIndex == index;
                final slot = _currentData.slots[index];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedSlotIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF9E1B1B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF9E1B1B)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color:
                              isSelected ? Colors.white : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          // Minimum order notice
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 14,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _currentData.minOrderText,
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Recent Pincode List Item
  Widget _buildRecentItem({
    required String pincode,
    required String area,
  }) {
    return InkWell(
      onTap: () => _selectRecent(pincode),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pincode,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    area,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFFCBD5E1),
            ),
          ],
        ),
      ),
    );
  }

  /// The Unserviceable Details Card (e.g. for pincode 741101)
  Widget _buildUnserviceableCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Amber Warning Icon & Title
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFD97706),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "We don't deliver to\n${_currentData.pincode} yet",
                  style: const TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Subtitle
          const Text(
            "We're adding new areas. Tell us where you are and we'll message you first.",
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: Color(0xFF64748B),
              height: 1.45,
            ),
          ),

          const SizedBox(height: 18),

          // "Notify me on" phone container
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 20,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Notify me on',
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // "Notify me when available" button
          SizedBox(
            height: 50,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "We'll notify you on ${_phoneController.text} when delivery starts in ${_currentData.pincode}!",
                      style: const TextStyle(fontFamily: 'Montserrat'),
                    ),
                    backgroundColor: const Color(0xFF1E293B),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9E1B1B),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'Notify me when available',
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
    );
  }

  /// "Browse rates anyway" Outlined Button
  Widget _buildBrowseRatesAnywayButton() {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () {
          final outlet = OutletLocation(
            id: 'pin_${_currentData.pincode}',
            name: _currentData.area,
            address: '${_currentData.area}, ${_currentData.cityState}',
            nextSlot: 'Delivery not available',
            displayShort:
                '${_currentData.pincode} · ${_currentData.area.split(',').first.trim()}',
          );
          widget.onLocationSelected?.call(outlet);
          Navigator.pop(context, outlet);
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFCD463E), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          backgroundColor: Colors.white,
        ),
        child: const Text(
          'Browse rates anyway',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9E1B1B),
          ),
        ),
      ),
    );
  }
}
