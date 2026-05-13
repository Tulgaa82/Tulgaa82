import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/user_controller.dart';
import '../../models/order_model.dart';
import '../../utils/constants.dart';

class UserOrdersTab extends StatelessWidget {
  const UserOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();

    return Obx(() {
      if (controller.myOrders.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 80, color: AppColors.lightGrey),
              SizedBox(height: 16),
              Text('Захиалга байхгүй байна',
                  style: TextStyle(color: AppColors.grey, fontSize: 16)),
              SizedBox(height: 8),
              Text('Рестораны дэлгэцээс захиалга өгнө үү',
                  style: TextStyle(color: AppColors.grey, fontSize: 13)),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.myOrders.length,
        itemBuilder: (ctx, i) =>
            _OrderCard(order: controller.myOrders[i]),
      );
    });
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  Color _statusColor(String s) {
    switch (s) {
      case 'pending': return AppColors.warning;
      case 'confirmed': return AppColors.primary;
      case 'preparing': return Colors.blue;
      case 'delivered': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.grey;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'pending': return AppStrings.pending;
      case 'confirmed': return AppStrings.confirmed;
      case 'preparing': return AppStrings.preparing;
      case 'delivered': return AppStrings.delivered;
      case 'cancelled': return AppStrings.cancelled;
      default: return s;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'pending': return Icons.hourglass_empty;
      case 'confirmed': return Icons.check_circle_outline;
      case 'preparing': return Icons.restaurant;
      case 'delivered': return Icons.done_all;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Дээд хэсэг
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.restaurantName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.secondary)),
                      const SizedBox(height: 4),
                      Text(
                        '#${order.id.substring(0, 6).toUpperCase()} • '
                        '${order.createdAt.year}/${order.createdAt.month}/${order.createdAt.day}',
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Төлөв
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: _statusColor(order.status).withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon(order.status),
                          size: 14,
                          color: _statusColor(order.status)),
                      const SizedBox(width: 4),
                      Text(
                        _statusLabel(order.status),
                        style: TextStyle(
                            color: _statusColor(order.status),
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Захиалгын зүйлүүд
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.name} × ${item.quantity}',
                              style: const TextStyle(
                                  color: AppColors.grey, fontSize: 13)),
                          Text('₮${item.totalPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 13)),
                        ],
                      ),
                    )),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Нийт дүн',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary)),
                    Text(
                      '₮${order.totalPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Төлөвийн мөрдөлт
          if (order.status != 'delivered' && order.status != 'cancelled')
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _statusColor(order.status).withOpacity(0.05),
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(_statusIcon(order.status),
                      size: 16, color: _statusColor(order.status)),
                  const SizedBox(width: 8),
                  Text(
                    _progressText(order.status),
                    style: TextStyle(
                        color: _statusColor(order.status),
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _progressText(String status) {
    switch (status) {
      case 'pending': return 'Ресторан таны захиалгыг хүлээж байна...';
      case 'confirmed': return 'Захиалга баталгаажлаа, бэлтгэж эхэллээ';
      case 'preparing': return 'Таны хоол бэлтгэгдэж байна...';
      default: return '';
    }
  }
}