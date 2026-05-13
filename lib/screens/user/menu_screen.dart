import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../controllers/user_controller.dart';
import '../../models/menu_model.dart';
import '../../utils/constants.dart';
import 'cart_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();
    final restaurant = controller.selectedRestaurant.value!;

    return Scaffold(
      appBar: AppBar(
        title: Text(restaurant.name),
        actions: [
          Obx(() => controller.cartCount > 0
              ? Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined),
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
                        child: Text('${controller.cartCount}',
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                )
              : const SizedBox()),
        ],
      ),
      body: Obx(() {
        if (controller.currentMenus.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant_menu_outlined,
                    size: 64, color: AppColors.lightGrey),
                SizedBox(height: 12),
                Text('Меню байхгүй байна',
                    style: TextStyle(color: AppColors.grey)),
              ],
            ),
          );
        }

        // Ангилалаар бүлэглэх
        final grouped = <String, List<MenuModel>>{};
        for (final m in controller.currentMenus) {
          grouped.putIfAbsent(m.category, () => []).add(m);
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: grouped.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                ...entry.value.map((menu) => _MenuCard(menu: menu)),
                const SizedBox(height: 8),
              ],
            );
          }).toList(),
        );
      }),
      // Сагсны доод хэсэг
      bottomNavigationBar: Obx(() => controller.cartCount > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () => Get.to(() => const CartScreen()),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${controller.cartCount} зүйл',
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                      const Text('Сагс харах',
                          style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      Text('₮${controller.cartTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            )
          : const SizedBox()),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final MenuModel menu;
  const _MenuCard({required this.menu});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Зураг
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: menu.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: menu.imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover)
                : Container(
                    width: 80,
                    height: 80,
                    color: AppColors.lightGrey,
                    child: const Icon(Icons.fastfood,
                        color: AppColors.grey, size: 32)),
          ),
          const SizedBox(width: 12),
          // Мэдээлэл
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(menu.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.secondary)),
                const SizedBox(height: 4),
                Text(menu.description,
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Text('₮${menu.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ],
            ),
          ),
          // Тоо хэмжээ удирдах
          Obx(() {
            final qty = controller.getCartQuantity(menu.id);
            return qty == 0
                ? ElevatedButton(
                    onPressed: () => controller.addToCart(menu),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(44, 36),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Icon(Icons.add, size: 20),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _QtyButton(
                        icon: Icons.remove,
                        onTap: () => controller.removeFromCart(menu.id),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text('$qty',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.secondary)),
                      ),
                      _QtyButton(
                        icon: Icons.add,
                        onTap: () => controller.addToCart(menu),
                      ),
                    ],
                  );
          }),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}