import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/admin_controller.dart';
import '../../models/menu_model.dart';
import '../../utils/constants.dart';

class AdminMenuTab extends StatelessWidget {
  const AdminMenuTab({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Scaffold(
      body: Obx(() {
        if (controller.selectedRestaurant.value == null) {
          return const Center(
            child: Text('Эхлээд ресторан сонгоно уу',
                style: TextStyle(color: AppColors.grey)),
          );
        }
        if (controller.menus.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.restaurant_menu_outlined,
                    size: 80, color: AppColors.lightGrey),
                const SizedBox(height: 16),
                const Text('Меню байхгүй байна',
                    style: TextStyle(color: AppColors.grey, fontSize: 16)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _showAddMenuDialog(context, controller),
                  icon: const Icon(Icons.add),
                  label: const Text('Меню нэмэх'),
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size(200, 48)),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.menus.length,
          itemBuilder: (ctx, i) {
            final m = controller.menus[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: m.imageUrl.isNotEmpty
                      ? Image.network(m.imageUrl,
                          width: 60, height: 60, fit: BoxFit.cover)
                      : Container(
                          width: 60,
                          height: 60,
                          color: AppColors.lightGrey,
                          child: const Icon(Icons.fastfood,
                              color: AppColors.grey)),
                ),
                title: Text(m.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text('₮${m.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(m.category,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.grey)),
                      ),
                    ]),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: AppColors.primary),
                      onPressed: () =>
                          _showEditMenuDialog(context, controller, m),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppColors.error),
                      onPressed: () =>
                          _confirmDelete(controller, m.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMenuDialog(context, controller),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: AppColors.white),
        label: const Text('Меню нэмэх',
            style: TextStyle(
                color: AppColors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showAddMenuDialog(BuildContext context, AdminController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _MenuFormSheet(controller: controller),
    );
  }

  void _showEditMenuDialog(
      BuildContext context, AdminController controller, MenuModel menu) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _MenuFormSheet(controller: controller, menu: menu),
    );
  }

  void _confirmDelete(AdminController controller, String id) {
    Get.dialog(AlertDialog(
      title: const Text('Устгах уу?'),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Болих')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40)),
          onPressed: () {
            Get.back();
            controller.deleteMenu(id);
          },
          child: const Text('Устгах'),
        ),
      ],
    ));
  }
}

class _MenuFormSheet extends StatefulWidget {
  final AdminController controller;
  final MenuModel? menu;
  const _MenuFormSheet({required this.controller, this.menu});

  @override
  State<_MenuFormSheet> createState() => _MenuFormSheetState();
}

class _MenuFormSheetState extends State<_MenuFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _priceCtrl;
  late String _category;
  File? _imageFile;

  final List<String> _categories = [
    'Үндсэн хоол', 'Зууш', 'Шөл', 'Салад',
    'Уух зүйл', 'Десерт', 'Бусад'
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.menu?.name ?? '');
    _descCtrl = TextEditingController(text: widget.menu?.description ?? '');
    _priceCtrl = TextEditingController(
        text: widget.menu?.price.toString() ?? '');
    _category = widget.menu?.category ?? 'Үндсэн хоол';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (widget.menu == null) {
        widget.controller.addMenu(
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: double.parse(_priceCtrl.text.trim()),
          category: _category,
          imageFile: _imageFile,
        );
      } else {
        final updated = MenuModel(
          id: widget.menu!.id,
          restaurantId: widget.menu!.restaurantId,
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: double.parse(_priceCtrl.text.trim()),
          imageUrl: widget.menu!.imageUrl,
          category: _category,
        );
        widget.controller.updateMenu(updated);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.menu == null ? AppStrings.addMenu : AppStrings.editMenu,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary),
              ),
              const SizedBox(height: 20),
              // Зураг
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(12),
                    image: _imageFile != null
                        ? DecorationImage(
                            image: FileImage(_imageFile!),
                            fit: BoxFit.cover)
                        : null,
                  ),
                  child: _imageFile == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: AppColors.grey),
                            Text('Зураг', style: TextStyle(color: AppColors.grey)),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Хоолны нэр'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Нэр оруулна уу' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Тайлбар'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Үнэ (₮)', prefixText: '₮ '),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Үнэ оруулна уу';
                  if (double.tryParse(v) == null) return 'Зөв тоо оруулна уу';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Ангилал'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 24),
              Obx(() => ElevatedButton(
                    onPressed:
                        widget.controller.isLoading.value ? null : _submit,
                    child: widget.controller.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: AppColors.white, strokeWidth: 2))
                        : Text(widget.menu == null ? 'Нэмэх' : 'Хадгалах'),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}