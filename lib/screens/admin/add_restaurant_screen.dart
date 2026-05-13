import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/admin_controller.dart';
import '../../utils/constants.dart';

class AddRestaurantScreen extends StatefulWidget {
  const AddRestaurantScreen({super.key});

  @override
  State<AddRestaurantScreen> createState() => _AddRestaurantScreenState();
}

class _AddRestaurantScreenState extends State<AddRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _openTimeController = TextEditingController(text: '09:00');
  final _closeTimeController = TextEditingController(text: '22:00');

  String _selectedCategory = 'Монгол хоол';
  File? _imageFile;
  // Улаанбаатар хотын төв
  double _lat = 47.9077;
  double _lng = 106.8832;

  final List<String> _categories = [
    'Монгол хоол',
    'Барууны хоол',
    'Хятад хоол',
    'Японы хоол',
    'Пицца',
    'Бургер',
    'Кафе',
    'Бусад',
  ];

  final AdminController _controller = Get.find<AdminController>();

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _openTimeController.dispose();
    _closeTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      controller.text =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _controller.addRestaurant(
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        lat: _lat,
        lng: _lng,
        openTime: _openTimeController.text,
        closeTime: _closeTimeController.text,
        phone: _phoneController.text.trim(),
        category: _selectedCategory,
        imageFile: _imageFile,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addRestaurant)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Зураг сонгох
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(16),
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
                                size: 48, color: AppColors.grey),
                            SizedBox(height: 8),
                            Text('Зураг сонгох',
                                style: TextStyle(color: AppColors.grey)),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              // Нэр
              _buildField(_nameController, 'Рестораны нэр', Icons.store),
              const SizedBox(height: 16),
              // Хаяг
              _buildField(_addressController, 'Хаяг', Icons.location_on_outlined),
              const SizedBox(height: 16),
              // Утас
              _buildField(_phoneController, 'Утасны дугаар', Icons.phone_outlined,
                  type: TextInputType.phone),
              const SizedBox(height: 16),
              // Ангилал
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
              // Цагийн хуваарь
              Row(
                children: [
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
                ],
              ),
              const SizedBox(height: 20),
              // Байршил сонгох map
              const Text('Байршил сонгох',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.secondary)),
              const SizedBox(height: 8),
              const Text('Газрын зураг дээр дарж байршлаа тэмдэглэнэ үү',
                  style: TextStyle(color: AppColors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 220,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(_lat, _lng),
                      initialZoom: 13,
                      onTap: (_, point) {
                        setState(() {
                          _lat = point.latitude;
                          _lng = point.longitude;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.restaurant_app',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(_lat, _lng),
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.location_pin,
                                color: AppColors.primary, size: 40),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Lat: ${_lat.toStringAsFixed(4)}, Lng: ${_lng.toStringAsFixed(4)}',
                  style:
                      const TextStyle(color: AppColors.grey, fontSize: 12)),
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

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) => v == null || v.isEmpty ? '$label оруулна уу' : null,
    );
  }
}