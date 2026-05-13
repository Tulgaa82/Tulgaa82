import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/user_controller.dart';
import '../../services/auth_service.dart';
import '../../services/restaurant_service.dart';
import '../../utils/constants.dart';
import 'user_map_tab.dart';
import 'user_restaurant_tab.dart';
import 'user_orders_tab.dart';
import 'cart_screen.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(RestaurantService());
    final controller = Get.put(UserController());
    final authService = Get.find<AuthService>();

    return Obx(() {
      final idx = controller.selectedTab.value;
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.restaurant, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              const Text(AppStrings.appName),
            ],
          ),
          actions: [
            // Сагсны товч
            Obx(() => controller.cartCount > 0
                ? Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined,
                            color: AppColors.secondary),
                        onPressed: () => Get.to(() => const CartScreen()),
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${controller.cartCount}',
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox()),
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.grey),
              onPressed: () => _confirmLogout(authService),
            ),
          ],
        ),
        body: IndexedStack(
          index: idx,
          children: const [
            UserRestaurantTab(),
            UserMapTab(),
            UserOrdersTab(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: idx,
          onDestinationSelected: (i) => controller.selectedTab.value = i,
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.primary.withOpacity(0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Нүүр',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map, color: AppColors.primary),
              label: 'Газрын зураг',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon:
                  Icon(Icons.receipt_long, color: AppColors.primary),
              label: 'Захиалга',
            ),
          ],
        ),
      );
    });
  }

  void _confirmLogout(AuthService authService) {
    Get.dialog(AlertDialog(
      title: const Text('Гарах уу?'),
      content: const Text('Та системээс гарахдаа итгэлтэй байна уу?'),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Болих')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40)),
          onPressed: () {
            Get.back();
            authService.logout();
          },
          child: const Text(AppStrings.logout),
        ),
      ],
    ));
  }
}