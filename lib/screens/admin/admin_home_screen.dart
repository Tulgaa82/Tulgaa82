import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin_controller.dart';
import '../../services/auth_service.dart';
import '../../services/restaurant_service.dart';
import '../../utils/constants.dart';
import 'admin_restaurant_tab.dart';
import 'admin_menu_tab.dart';
import 'admin_orders_tab.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(RestaurantService());
    final controller = Get.put(AdminController());
    final authService = Get.find<AuthService>();

    return Obx(() {
      final tabIndex = controller.selectedTab.value;
      return Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.store, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Obx(() => Text(
                    controller.selectedRestaurant.value?.name ??
                        AppStrings.adminPanel,
                    style: const TextStyle(fontSize: 16),
                  )),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.grey),
              onPressed: () => _confirmLogout(authService),
              tooltip: AppStrings.logout,
            ),
          ],
        ),
        body: IndexedStack(
          index: tabIndex,
          children: const [
            AdminRestaurantTab(),
            AdminMenuTab(),
            AdminOrdersTab(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabIndex,
          onDestinationSelected: (i) => controller.selectedTab.value = i,
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.primary.withOpacity(0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.store_outlined),
              selectedIcon: Icon(Icons.store, color: AppColors.primary),
              label: 'Ресторан',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon:
                  Icon(Icons.restaurant_menu, color: AppColors.primary),
              label: 'Меню',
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