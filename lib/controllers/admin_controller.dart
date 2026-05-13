import 'dart:io';
import 'package:get/get.dart';
import '../models/restaurant_model.dart';
import '../models/menu_model.dart';
import '../models/order_model.dart';
import '../services/restaurant_service.dart';
import '../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminController extends GetxController {
  final RestaurantService _restaurantService = Get.find<RestaurantService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxList<RestaurantModel> myRestaurants = <RestaurantModel>[].obs;
  final RxList<MenuModel> menus = <MenuModel>[].obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<RestaurantModel?> selectedRestaurant = Rx<RestaurantModel?>(null);
  final RxInt selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadMyRestaurants();
  }

  void _loadMyRestaurants() {
    final uid = _authService.currentUser.value?.uid ?? '';
    _restaurantService.getMyRestaurants(uid).listen((list) {
      myRestaurants.value = list;
      if (list.isNotEmpty && selectedRestaurant.value == null) {
        selectRestaurant(list.first);
      }
    });
  }

  void selectRestaurant(RestaurantModel r) {
    selectedRestaurant.value = r;
    _loadMenus(r.id);
    _loadOrders(r.id);
  }

  void _loadMenus(String restaurantId) {
    _restaurantService.getMenusByRestaurant(restaurantId).listen((list) {
      menus.value = list;
    });
  }

  void _loadOrders(String restaurantId) {
    FirebaseFirestore.instance
        .collection('orders')
        .where('restaurantId', isEqualTo: restaurantId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      orders.value = snap.docs
          .map((d) => OrderModel.fromJson(d.data(), d.id))
          .toList();
    });
  }

  // ── Ресторан ──────────────────────────────────────────

  Future<void> addRestaurant({
    required String name,
    required String address,
    required double lat,
    required double lng,
    required String openTime,
    required String closeTime,
    required String phone,
    required String category,
    File? imageFile,
  }) async {
    try {
      isLoading.value = true;
      String imageUrl = '';
      // if (imageFile != null) {
      //   imageUrl = await _restaurantService.uploadImage(imageFile, 'restaurants');
      // }
      final restaurant = RestaurantModel(
        id: '',
        name: name,
        address: address,
        lat: lat,
        lng: lng,
        imageUrl: imageUrl,
        openTime: openTime,
        closeTime: closeTime,
        ownerId: _authService.currentUser.value?.uid ?? '',
        phone: phone,
        category: category,
      );
      await _restaurantService.addRestaurant(restaurant);
      Get.back();
      Get.snackbar('Амжилттай', 'Ресторан нэмэгдлээ');
    } catch (e) {
      Get.snackbar('Алдаа', 'Ресторан нэмэхэд алдаа гарлаа');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateRestaurant(RestaurantModel restaurant) async {
    try {
      isLoading.value = true;
      await _restaurantService.updateRestaurant(restaurant);
      Get.back();
      Get.snackbar('Амжилттай', 'Мэдээлэл шинэчлэгдлээ');
    } catch (e) {
      Get.snackbar('Алдаа', 'Шинэчлэхэд алдаа гарлаа');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteRestaurant(String id) async {
    try {
      await _restaurantService.deleteRestaurant(id);
      Get.snackbar('Амжилттай', 'Ресторан устгагдлаа');
    } catch (e) {
      Get.snackbar('Алдаа', 'Устгахад алдаа гарлаа');
    }
  }

  // ── Меню ──────────────────────────────────────────────

  Future<void> addMenu({
    required String name,
    required String description,
    required double price,
    required String category,
    File? imageFile,
  }) async {
    try {
      isLoading.value = true;
      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await _restaurantService.uploadImage(imageFile, 'menus');
      }
      final menu = MenuModel(
        id: '',
        restaurantId: selectedRestaurant.value?.id ?? '',
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        category: category,
      );
      await _restaurantService.addMenu(menu);
      Get.back();
      Get.snackbar('Амжилттай', 'Меню нэмэгдлээ');
    } catch (e) {
      Get.snackbar('Алдаа', 'Меню нэмэхэд алдаа гарлаа');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateMenu(MenuModel menu) async {
    try {
      isLoading.value = true;
      await _restaurantService.updateMenu(menu);
      Get.back();
      Get.snackbar('Амжилттай', 'Меню шинэчлэгдлээ');
    } catch (e) {
      Get.snackbar('Алдаа', 'Шинэчлэхэд алдаа гарлаа');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteMenu(String id) async {
    try {
      await _restaurantService.deleteMenu(id);
      Get.snackbar('Амжилттай', 'Меню устгагдлаа');
    } catch (e) {
      Get.snackbar('Алдаа', 'Устгахад алдаа гарлаа');
    }
  }

  // ── Захиалга ──────────────────────────────────────────

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .update({'status': status});
      Get.snackbar('Амжилттай', 'Захиалгын төлөв шинэчлэгдлээ');
    } catch (e) {
      Get.snackbar('Алдаа', 'Төлөв шинэчлэхэд алдаа гарлаа');
    }
  }
}