import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/user_controller.dart';
import '../../utils/constants.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _noteController = TextEditingController();
  final controller = Get.find<UserController>();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _placeOrder() {
    Get.dialog(AlertDialog(
      title: const Text('Захиалга өгөх үү?'),
      content: Text(
          '${controller.selectedRestaurant.value?.name}\nНийт: ₮${controller.cartTotal.toStringAsFixed(0)}'),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Болих')),
        ElevatedButton(
          onPressed: () {
            Get.back();
            controller.placeOrder(_noteController.text.trim());
            Get.back();
          },
          child: const Text('Захиалах'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.cart),
        actions: [
          TextButton(
            onPressed: () => controller.clearCart(),
            child: const Text('Цэвэрлэх',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.cartItems.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined,
                    size: 80, color: AppColors.lightGrey),
                SizedBox(height: 16),
                Text('Сагс хоосон байна',
                    style: TextStyle(color: AppColors.grey, fontSize: 16)),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Рестораны нэр
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(children: [
                      const Icon(Icons.store,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        controller.selectedRestaurant.value?.name ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  // Сагсны зүйлүүд
                  ...controller.cartItems.map((item) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6),
                          ],
                        ),
                        child: Row(children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondary)),
                                const SizedBox(height: 4),
                                Text('₮${item.price.toStringAsFixed(0)} × ${item.quantity}',
                                    style: const TextStyle(
                                        color: AppColors.grey, fontSize: 13)),
                              ],
                            ),
                          ),
                          // Тоо хэмжээ
                          Row(children: [
                            _QtyBtn(
                              icon: Icons.remove,
                              onTap: () =>
                                  controller.removeFromCart(item.menuId),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('${item.quantity}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                            ),
                            _QtyBtn(
                              icon: Icons.add,
                              onTap: () {
                                final menu = controller.currentMenus
                                    .firstWhereOrNull(
                                        (m) => m.id == item.menuId);
                                if (menu != null) controller.addToCart(menu);
                              },
                            ),
                          ]),
                          const SizedBox(width: 12),
                          Text(
                            '₮${item.totalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 15),
                          ),
                        ]),
                      )),
                  const SizedBox(height: 16),
                  // Тэмдэглэл
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Тэмдэглэл (заавал биш)',
                      hintText:
                          'Жишээ: Давсгүй, хурц биш гэх мэт...',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Нийт дүн
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6),
                      ],
                    ),
                    child: Column(children: [
                      _SummaryRow('Нийт зүйл',
                          '${controller.cartCount} ширхэг'),
                      const SizedBox(height: 8),
                      const Divider(),
                      const SizedBox(height: 8),
                      _SummaryRow(
                        'Нийт дүн',
                        '₮${controller.cartTotal.toStringAsFixed(0)}',
                        isBold: true,
                        valueColor: AppColors.primary,
                      ),
                    ]),
                  ),
                ],
              ),
            ),
            // Захиалах товч
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Obx(() => ElevatedButton(
                      onPressed:
                          controller.isLoading.value ? null : _placeOrder,
                      child: controller.isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: AppColors.white, strokeWidth: 2))
                          : const Text(AppStrings.checkout),
                    )),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 15, color: AppColors.primary),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value,
      {this.isBold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isBold ? AppColors.secondary : AppColors.grey,
                fontWeight:
                    isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 16 : 14)),
        Text(value,
            style: TextStyle(
                color: valueColor ?? AppColors.secondary,
                fontWeight:
                    isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 16 : 14)),
      ],
    );
  }
}