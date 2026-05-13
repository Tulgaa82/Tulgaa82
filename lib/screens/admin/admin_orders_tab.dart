import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/admin_controller.dart';
import '../../models/order_model.dart';
import '../../utils/constants.dart';

class AdminOrdersTab extends StatelessWidget {
  const AdminOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Obx(() {
      if (controller.orders.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 80, color: AppColors.lightGrey),
              SizedBox(height: 16),
              Text('Захиалга байхгүй байна',
                  style: TextStyle(color: AppColors.grey, fontSize: 16)),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.orders.length,
        itemBuilder: (ctx, i) {
          final order = controller.orders[i];
          return _OrderCard(order: order, controller: controller);
        },
      );
    });
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final AdminController controller;

  const _OrderCard({required this.order, required this.controller});

  Color _statusColor(String status) {
    switch (status) {
      case 'pending': return AppColors.warning;
      case 'confirmed': return AppColors.primary;
      case 'preparing': return Colors.blue;
      case 'delivered': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending': return AppStrings.pending;
      case 'confirmed': return AppStrings.confirmed;
      case 'preparing': return AppStrings.preparing;
      case 'delivered': return AppStrings.delivered;
      case 'cancelled': return AppStrings.cancelled;
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Дээд хэсэг
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('#${order.id.substring(0, 6).toUpperCase()}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.secondary)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: _statusColor(order.status).withOpacity(0.5)),
                  ),
                  child: Text(
                    _statusLabel(order.status),
                    style: TextStyle(
                        color: _statusColor(order.status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.person_outline, size: 14, color: AppColors.grey),
              const SizedBox(width: 4),
              Text(order.userName,
                  style: const TextStyle(color: AppColors.grey, fontSize: 13)),
              const SizedBox(width: 12),
              const Icon(Icons.access_time, size: 14, color: AppColors.grey),
              const SizedBox(width: 4),
              Text(
                '${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            ]),
            const Divider(height: 20),
            // Захиалгын зүйлүүд
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.name} × ${item.quantity}',
                          style: const TextStyle(fontSize: 13)),
                      Text('₮${item.totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.secondary)),
                    ],
                  ),
                )),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Нийт дүн',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('₮${order.totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.primary)),
              ],
            ),
            if (order.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Тэмдэглэл: ${order.note}',
                  style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 12,
                      fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 12),
            // Төлөв өөрчлөх товчнууд
            if (order.status != 'delivered' && order.status != 'cancelled')
              Row(
                children: [
                  if (order.status == 'pending') ...[
                    _ActionButton(
                      label: 'Баталгаажуулах',
                      color: AppColors.primary,
                      onTap: () => controller.updateOrderStatus(
                          order.id, 'confirmed'),
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      label: 'Цуцлах',
                      color: AppColors.error,
                      onTap: () => controller.updateOrderStatus(
                          order.id, 'cancelled'),
                    ),
                  ],
                  if (order.status == 'confirmed')
                    _ActionButton(
                      label: 'Бэлтгэж байна',
                      color: Colors.blue,
                      onTap: () => controller.updateOrderStatus(
                          order.id, 'preparing'),
                    ),
                  if (order.status == 'preparing')
                    _ActionButton(
                      label: 'Хүргэгдсэн',
                      color: AppColors.success,
                      onTap: () => controller.updateOrderStatus(
                          order.id, 'delivered'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.white)),
      ),
    );
  }
}