import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/restaurant_model.dart';
import '../models/menu_model.dart';
import '../models/order_model.dart';
import '../services/restaurant_service.dart';
import '../services/auth_service.dart';

class UserController extends GetxController {
  final RestaurantService _restaurantService = Get.find<RestaurantService>();
  final AuthService _authService = Get.find<AuthService>();

  final RxList<RestaurantModel> allRestaurants = <RestaurantModel>[].obs;
  final RxList<RestaurantModel> filteredRestaurants = <RestaurantModel>[].obs;
  final RxList<MenuModel> currentMenus = <MenuModel>[].obs;
  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxList<OrderModel> myOrders = <OrderModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxInt selectedTab = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = 'Бүгд'.obs;
  final Rx<RestaurantModel?> selectedRestaurant = Rx<RestaurantModel?>(null);

  final List<String> categories = [
    'Бүгд', 'Монгол хоол', 'Барууны хоол',
    'Хятад хоол', 'Японы хоол', 'Пицца', 'Бургер', 'Кафе',
  ];

  double get cartTotal =>
      cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  int get cartCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  @override
  void onInit() {
    super.onInit();
    _loadRestaurants();
    _loadMyOrders();
    ever(searchQuery, (_) => _filterRestaurants());
    ever(selectedCategory, (_) => _filterRestaurants());
  }

  void _loadRestaurants() {
    _restaurantService.getRestaurants().listen((list) {
      allRestaurants.value = list;
      _filterRestaurants();
    });
  }

  void _filterRestaurants() {
    var result = allRestaurants.toList();
    if (selectedCategory.value != 'Бүгд') {
      result = result
          .where((r) => r.category == selectedCategory.value)
          .toList();
    }
    if (searchQuery.value.isNotEmpty) {
      result = result
          .where((r) =>
              r.name
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              r.address
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }
    filteredRestaurants.value = result;
  }

  void loadMenus(RestaurantModel restaurant) {
    selectedRestaurant.value = restaurant;
    _restaurantService
        .getMenusByRestaurant(restaurant.id)
        .listen((list) => currentMenus.value = list);
  }

  void _loadMyOrders() {
    final uid = _authService.currentUser.value?.uid ?? '';
    FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      myOrders.value =
          snap.docs.map((d) => OrderModel.fromJson(d.data(), d.id)).toList();
    });
  }

  // ── Сагс ──────────────────────────────────────────────

  void addToCart(MenuModel menu) {
    final idx = cartItems.indexWhere((c) => c.menuId == menu.id);
    if (idx >= 0) {
      cartItems[idx].quantity++;
      cartItems.refresh();
    } else {
      cartItems.add(CartItem(
        menuId: menu.id,
        name: menu.name,
        price: menu.price,
        quantity: 1,
        imageUrl: menu.imageUrl,
      ));
    }
  }

  void removeFromCart(String menuId) {
    final idx = cartItems.indexWhere((c) => c.menuId == menuId);
    if (idx >= 0) {
      if (cartItems[idx].quantity > 1) {
        cartItems[idx].quantity--;
        cartItems.refresh();
      } else {
        cartItems.removeAt(idx);
      }
    }
  }

  void clearCart() => cartItems.clear();

  int getCartQuantity(String menuId) {
    final idx = cartItems.indexWhere((c) => c.menuId == menuId);
    return idx >= 0 ? cartItems[idx].quantity : 0;
  }

  // ── Захиалга ──────────────────────────────────────────

  Future<void> placeOrder(String note) async {
    if (cartItems.isEmpty) return;
    try {
      isLoading.value = true;
      final user = _authService.currentUser.value!;
      final restaurant = selectedRestaurant.value!;
      final order = OrderModel(
        id: '',
        userId: user.uid,
        userName: user.name,
        restaurantId: restaurant.id,
        restaurantName: restaurant.name,
        items: List.from(cartItems),
        totalPrice: cartTotal,
        status: 'pending',
        note: note,
        createdAt: DateTime.now(),
      );
      await FirebaseFirestore.instance
          .collection('orders')
          .add(order.toJson());
      clearCart();
      selectedTab.value = 2;
      Get.snackbar('Амжилттай', 'Захиалга амжилттай илгээгдлээ!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Алдаа', 'Захиалга өгөхөд алдаа гарлаа');
    } finally {
      isLoading.value = false;
    }
  }
}