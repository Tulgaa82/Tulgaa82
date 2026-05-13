import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/user_controller.dart';
import '../../models/restaurant_model.dart';
import '../../utils/constants.dart';
import 'menu_screen.dart';
import 'dart:ui' as ui;

class UserMapTab extends StatelessWidget {
  const UserMapTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();

    return Obx(() {
      final restaurants = controller.allRestaurants;

      return Stack(
        children: [
          FlutterMap(
            options: const MapOptions(
              // Улаанбаатар хотын төв
              initialCenter: LatLng(47.9077, 106.8832),
              initialZoom: 13,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.restaurant_app',
              ),
              MarkerLayer(
                markers: restaurants.map((r) {
                  return Marker(
                    point: LatLng(r.lat, r.lng),
                    width: 48,
                    height: 56,
                    child: GestureDetector(
                      onTap: () => _showRestaurantCard(context, r, controller),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: r.isOpen
                                  ? AppColors.primary
                                  : AppColors.grey,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.restaurant,
                                color: AppColors.white, size: 18),
                          ),
                          CustomPaint(
                            size: const Size(12, 8),
                            painter: _TrianglePainter(
                              color: r.isOpen
                                  ? AppColors.primary
                                  : AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          // Дээд тайлбар
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${restaurants.length} ресторан олдлоо',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  void _showRestaurantCard(
      BuildContext context, RestaurantModel r, UserController controller) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Зураг
            if (r.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  r.imageUrl,
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(r.name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: r.isOpen
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    r.isOpen ? 'Нээлттэй' : 'Хаалттай',
                    style: TextStyle(
                      color: r.isOpen ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.location_on_outlined,
                  size: 16, color: AppColors.grey),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(r.address,
                      style: const TextStyle(
                          color: AppColors.grey, fontSize: 13))),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.access_time, size: 16, color: AppColors.grey),
              const SizedBox(width: 6),
              Text('${r.openTime} - ${r.closeTime}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13)),
              const SizedBox(width: 12),
              const Icon(Icons.phone_outlined,
                  size: 16, color: AppColors.grey),
              const SizedBox(width: 6),
              Text(r.phone,
                  style:
                      const TextStyle(color: AppColors.grey, fontSize: 13)),
            ]),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: r.isOpen
                  ? () {
                      Get.back();
                      controller.loadMenus(r);
                      Get.to(() => const MenuScreen());
                    }
                  : null,
              child: Text(r.isOpen ? 'Меню үзэх' : 'Хаалттай байна'),
            ),
          ],
        ),
      ),
    );
  }
}

// Map marker-ын доод гурвалжин
class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}