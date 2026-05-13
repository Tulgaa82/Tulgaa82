import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/admin_controller.dart';
import '../../models/restaurant_model.dart';
import '../../utils/constants.dart';

class EditRestaurantScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  const EditRestaurantScreen({super.key, required this.restaurant});

  @override
  State<EditRestaurantScreen> createState() => _EditRestaurantScreenState();
}

class _EditRestaurantScreenState extends State<EditRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _openTimeController;
  late TextEditingController _closeTimeController;
  late String _selectedCategory;
  late double _lat;
  late double _lng;
  late bool _isOpen;

  final List<String> _categories = [
    'Монгол хоол', 'Барууны хоол', 'Хятад хоол',
    'Японы хоол', 'Пицца', 'Бургер', 'Кафе', 'Бусад',
  ];

  final AdminController _controller = Get.find<AdminController>();

  @override
  void initState() {
    super.initState();
    final r = widget.restaurant;
    _nameController = TextEditingController(text: r.name);
    _addressController = TextEditingController(text: r.address);
    _phoneController = TextEditingController(text: r.phone);
    _openTimeController = TextEditingController(text: r.openTime);
    _closeTimeController = TextEditingController(text: r.closeTime);
    _selectedCategory = r.category;
    _lat = r.lat;
    _lng = r.lng;
    _isOpen = r.isOpen;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _openTimeController.dispose();
    _closeTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final time = await showTimePicker(
        context: context, initialTime: TimeOfDay.now());
    if (time != null) {
      ctrl.text =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final updated = RestaurantModel(
        id: widget.restaurant.id,
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        lat: _lat,
        lng: _lng,
        imageUrl: widget.restaurant.imageUrl,
        openTime: _openTimeController.text,
        closeTime: _closeTimeController.text,
        ownerId: widget.restaurant.ownerId,
        phone: _phoneController.text.trim(),
        category: _selectedCategory,
        rating: widget.restaurant.rating,
        isOpen: _isOpen,
      );
      _controller.updateRestaurant(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.editRestaurant)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField(_nameController, 'Рестораны нэр', Icons.store),
              const SizedBox(height: 16),
              _buildField(_addressController, 'Хаяг', Icons.location_on_outlined),
              const SizedBox(height: 16),
              _buildField(_phoneController, 'Утас', Icons.phone_outlined,
                  type: TextInputType.phone),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Ангилал',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _openTimeController,
                    readOnly: true,
                    onTap: () => _pickTime(_openTimeController),
                    decoration: InputDecoration(
                      labelText: AppStrings.openTime,
                      prefixIcon: const Icon(Icons.access_time),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _closeTimeController,
                    readOnly: true,
                    onTap: () => _pickTime(_closeTimeController),
                    decoration: InputDecoration(
                      labelText: AppStrings.closeTime,
                      prefixIcon: const Icon(Icons.access_time_filled),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              // Нээлттэй/хаалттай toggle
              SwitchListTile(
                value: _isOpen,
                onChanged: (v) => setState(() => _isOpen = v),
                title: const Text('Нээлттэй эсэх'),
                activeColor: AppColors.primary,
                tileColor: AppColors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(height: 16),
              // Байршил засах map
              const Text('Байршил',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.secondary)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 200,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(_lat, _lng),
                      initialZoom: 13,
                      onTap: (_, point) => setState(() {
                        _lat = point.latitude;
                        _lng = point.longitude;
                      }),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.restaurant_app',
                      ),
                      MarkerLayer(markers: [
                        Marker(
                          point: LatLng(_lat, _lng),
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_pin,
                              color: AppColors.primary, size: 40),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Obx(() => ElevatedButton(
                    onPressed: _controller.isLoading.value ? null : _submit,
                    child: _controller.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: AppColors.white, strokeWidth: 2))
                        : const Text('Хадгалах'),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon,
      {TextInputType type = TextInputType.text}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) => v == null || v.isEmpty ? '$label оруулна уу' : null,
    );
  }
}