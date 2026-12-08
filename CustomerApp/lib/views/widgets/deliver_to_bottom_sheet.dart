import 'package:flutter/material.dart';
import '../../core/services/location_service.dart';
import '../../core/utils/responsive.dart';
import '../location/location_permission_screen.dart';
import '../location/pincode_serviceable_screen.dart';

class OutletLocation {
  final String id;
  final String name;
  final String address;
  final String? nextSlot;
  final String displayShort;

  const OutletLocation({
    required this.id,
    required this.name,
    required this.address,
    this.nextSlot,
    required this.displayShort,
  });
}

class DeliverToBottomSheet extends StatefulWidget {
  final String initialSelectedId;
  final bool? isLocationEnabled;
  final ValueChanged<OutletLocation> onLocationSelected;

  const DeliverToBottomSheet({
    super.key,
    this.initialSelectedId = 'kitchen_2',
    this.isLocationEnabled,
    required this.onLocationSelected,
  });

  static Future<void> show({
    required BuildContext context,
    String initialSelectedId = 'kitchen_2',
    bool? isLocationEnabled,
    required ValueChanged<OutletLocation> onLocationSelected,
  }) {
    final isTablet = Responsive.isTablet(context);

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (ctx) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 500 : double.infinity,
            ),
            child: DeliverToBottomSheet(
              initialSelectedId: initialSelectedId,
              isLocationEnabled: isLocationEnabled,
              onLocationSelected: onLocationSelected,
            ),
          ),
        );
      },
    );
  }

  @override
  State<DeliverToBottomSheet> createState() => _DeliverToBottomSheetState();
}

class _DeliverToBottomSheetState extends State<DeliverToBottomSheet> {
  late String _selectedId;
  final TextEditingController _searchController = TextEditingController();

  static const List<OutletLocation> _outlets = [
    OutletLocation(
      id: 'kitchen_2',
      name: 'Kitchen 2 - Park Street',
      address: '22 Park Street, Kolkata 700016',
      nextSlot: 'Next slot: tomorrow 6–8 AM',
      displayShort: '700016 · Park Street',
    ),
    OutletLocation(
      id: 'kitchen_1',
      name: 'Kitchen 1 - Salt Lake',
      address: 'Sector V, Salt Lake 700091',
      nextSlot: null,
      displayShort: '700091 · Salt Lake',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectOutlet(OutletLocation outlet) {
    setState(() {
      _selectedId = outlet.id;
    });
    widget.onLocationSelected(outlet);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        bottomInset > 0 ? bottomInset + 16 : bottomPadding + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Top Drag Handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Title ("Deliver to") & Close Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Deliver to',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Search Bar
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF94A3B8),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      final clean = val.trim();
                      if (clean.length == 6 && int.tryParse(clean) != null) {
                        final nav = Navigator.of(context);
                        nav.pop();
                        nav.push(
                          MaterialPageRoute(
                            builder: (_) => PincodeServiceableScreen(
                              initialPincode: clean,
                              onLocationSelected: (outlet) {
                                widget.onLocationSelected(outlet);
                              },
                            ),
                          ),
                        );
                      }
                    },
                    onSubmitted: (val) {
                      final clean = val.trim();
                      if (clean.isNotEmpty) {
                        final nav = Navigator.of(context);
                        nav.pop();
                        nav.push(
                          MaterialPageRoute(
                            builder: (_) => PincodeServiceableScreen(
                              initialPincode: clean,
                              onLocationSelected: (outlet) {
                                widget.onLocationSelected(outlet);
                              },
                            ),
                          ),
                        );
                      }
                    },
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 13,
                      color: Color(0xFF1E293B),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search area, street or pincode',
                      hintStyle: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4. "Use my current location" Action Card
          InkWell(
            onTap: () async {
              // Check if location is enabled (defaults to false until user allows access)
              final isEnabled = widget.isLocationEnabled ??
                  await LocationService.isLocationEnabled();

              if (!mounted) return;

              if (!isEnabled) {
                // Device location is OFF -> show 1st image (LocationPermissionScreen)
                final nav = Navigator.of(context);
                nav.pop(); // Close bottom sheet
                nav.push(
                  MaterialPageRoute(
                    builder: (_) => LocationPermissionScreen(
                      onLocationSelected: (loc) {
                        widget.onLocationSelected(loc);
                      },
                    ),
                  ),
                );
              } else {
                // Device location is ON -> directly select current location without showing 1st image
                const currentLoc = OutletLocation(
                  id: 'gps_current',
                  name: 'Current Location',
                  address: 'Salt Lake, Kolkata 700091',
                  displayShort: '700091 · Salt Lake',
                );
                _selectOutlet(currentLoc);
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFDEEEB),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: Color(0xFFCD463E),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Use my current location',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFCD463E),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'GPS · Salt Lake, Kolkata 700091',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFCBD5E1),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 5. Section Header ("YOUR OUTLETS")
          const Text(
            'YOUR OUTLETS',
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),

          // 6. Outlets List
          for (final outlet in _outlets) ...[
            _buildOutletCard(outlet),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 4),

          // 7. "Add a new address" Dashed Card
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Opening Add New Address...'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              painter: _DeliverToDashedRRectPainter(
                color: const Color(0xFFCBD5E1),
                strokeWidth: 1.2,
                dash: 5.0,
                gap: 5.0,
                radius: 16.0,
              ),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.add_rounded,
                      color: Color(0xFFCD463E),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Add a new address',
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFCD463E),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 8. Footer Info
          Row(
            children: const [
              Icon(
                Icons.info_outline_rounded,
                size: 13,
                color: Color(0xFF94A3B8),
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Prices, stock and delivery slots update for the new area.',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 11,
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

  Widget _buildOutletCard(OutletLocation outlet) {
    final isSelected = _selectedId == outlet.id;

    return InkWell(
      onTap: () => _selectOutlet(outlet),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFDF0EE) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFCD463E) : const Color(0xFFF1F5F9),
            width: isSelected ? 1.4 : 1.2,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Location Pin Circle
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.location_on_outlined,
                color: isSelected ? const Color(0xFFCD463E) : const Color(0xFF94A3B8),
                size: 18,
              ),
            ),
            const SizedBox(width: 12),

            // Text Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    outlet.name,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    outlet.address,
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (outlet.nextSlot != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      outlet.nextSlot!,
                      style: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFCD463E),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Radio Button Indicator (Outer Ring + Concentric Dot)
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFCD463E)
                      : const Color(0xFFCBD5E1),
                  width: isSelected ? 2.0 : 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFCD463E),
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliverToDashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double radius;

  _DeliverToDashedRRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final length = (distance + dash < metric.length)
            ? dash
            : metric.length - distance;
        final extractPath = metric.extractPath(distance, distance + length);
        canvas.drawPath(extractPath, paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DeliverToDashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap ||
      oldDelegate.radius != radius;
}

