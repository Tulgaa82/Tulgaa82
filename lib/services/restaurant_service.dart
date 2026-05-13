import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import '../models/restaurant_model.dart';
import '../models/menu_model.dart';

class RestaurantService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  //final FirebaseStorage _storage = FirebaseStorage.instance;
  //storage авхад visa хэрэг болсон тул хаасан
  // Ресторан

  Future<String> addRestaurant(RestaurantModel restaurant) async {
    final doc = await _firestore.collection('restaurants').add(restaurant.toJson());
    return doc.id;
  }

  Future<void> updateRestaurant(RestaurantModel restaurant) async {
    await _firestore
        .collection('restaurants')
        .doc(restaurant.id)
        .update(restaurant.toJson());
  }

  Future<void> deleteRestaurant(String id) async {
    await _firestore.collection('restaurants').doc(id).delete();
  }

  Stream<List<RestaurantModel>> getRestaurants() {
    return _firestore.collection('restaurants').snapshots().map((snap) =>
        snap.docs.map((d) => RestaurantModel.fromJson(d.data(), d.id)).toList());
  }

  Stream<List<RestaurantModel>> getMyRestaurants(String ownerId) {
    return _firestore
        .collection('restaurants')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => RestaurantModel.fromJson(d.data(), d.id)).toList());
  }

  Future<RestaurantModel?> getRestaurantById(String id) async {
    final doc = await _firestore.collection('restaurants').doc(id).get();
    if (doc.exists) return RestaurantModel.fromJson(doc.data()!, doc.id);
    return null;
  }

  // Меню 

  Future<void> addMenu(MenuModel menu) async {
    await _firestore.collection('menus').add(menu.toJson());
  }

  Future<void> updateMenu(MenuModel menu) async {
    await _firestore.collection('menus').doc(menu.id).update(menu.toJson());
  }

  Future<void> deleteMenu(String id) async {
    await _firestore.collection('menus').doc(id).delete();
  }

  Stream<List<MenuModel>> getMenusByRestaurant(String restaurantId) {
    return _firestore
        .collection('menus')
        .where('restaurantId', isEqualTo: restaurantId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => MenuModel.fromJson(d.data(), d.id)).toList());
  }

  // ── Зураг upload ──────────────────────────────────────

  Future<String> uploadImage(File file, String folder) async {
    // final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    // final ref = _storage.ref().child('$folder/$fileName.jpg');
    // await ref.putFile(file);
    // return await ref.getDownloadURL();
    return '';
  }
}