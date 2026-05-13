import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin_controller.dart';
import '../../utils/constants.dart';
import 'add_restaurant_screen.dart';
import 'edit_restaurant_screen.dart';

class AdminRestaurantTab extends StatelessWidget {
  const AdminRestaurantTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Scaffold(
      body: Obx(() {
        if (controller.myRestaurants.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.store_outlined,
                    size: 80, color: AppColors.lightGrey),
                const SizedBox(height: 16),
                const Text('Ресторан байхгүй байна',
                    style: TextStyle(color: AppColors.grey, fontSize: 16)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const AddRestaurantScreen()),
                  icon: const Icon(Icons.add),
                  label: const Text('Ресторан нэмэх'),
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size(200, 48)),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.myRestaurants.length,
          itemBuilder: (ctx, i) {
            final r = controller.myRestaurants[i];
            final isSelected = controller.selectedRestaurant.value?.id == r.id;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => controller.selectRestaurant(r),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Зураг
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: r.imageUrl.isNotEmpty
                            ? Image.network(r.imageUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover)
                            : Container(
                                width: 70,
                                height: 70,
                                color: AppColors.lightGrey,
                                child: const Icon(Icons.store,
                                    color: AppColors.grey, size: 32),
                              ),
                      ),
                      const SizedBox(width: 16),
                      // Мэдээлэл
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppColors.secondary)),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 14, color: AppColors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                  child: Text(r.address,
                                      style: const TextStyle(
                                          color: AppColors.grey, fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis)),
                            ]),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.access_time,
                                  size: 14, color: AppColors.grey),
                              const SizedBox(width: 4),
                              Text('${r.openTime} - ${r.closeTime}',
                                  style: const TextStyle(
                                      color: AppColors.grey, fontSize: 13)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: r.isOpen
                                      ? AppColors.success.withOpacity(0.1)
                                      : AppColors.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  r.isOpen ? 'Нээлттэй' : 'Хаалттай',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: r.isOpen
                                        ? AppColors.success
                                        : AppColors.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ]),
                          ],
                        ),
                      ),
                      // Үйлдлүүд
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                color: AppColors.primary),
                            onPressed: () =>
                                Get.to(() => EditRestaurantScreen(restaurant: r)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.error),
                            onPressed: () => _confirmDelete(controller, r.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const AddRestaurantScreen()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: AppColors.white),
        label: const Text('Нэмэх',
            style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _confirmDelete(AdminController controller, String id) {
    Get.dialog(AlertDialog(
      title: const Text('Устгах уу?'),
      content: const Text('Ресторан болон бүх мэдээлэл устгагдана.'),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Болих')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40)),
          onPressed: () {
            Get.back();
            controller.deleteRestaurant(id);
          },
          child: const Text('Устгах'),
        ),
      ],
    ));
  }
}