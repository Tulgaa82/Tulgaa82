import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../screens/auth/login_screen.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/user/user_home_screen.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Auth state өөрчлөгдөхийг ажиглана
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        currentUser.value = null;
      }
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        currentUser.value = UserModel.fromJson(doc.data()!);
      }
    } catch (e) {
      Get.snackbar('Алдаа', 'Хэрэглэгчийн мэдээлэл ачааллахад алдаа гарлаа');
    }
  }

  // Бүртгүүлэх
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    try {
      isLoading.value = true;
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = UserModel(
        uid: credential.user!.uid,
        name: name,
        email: email,
        phone: phone,
        role: role,
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(user.toJson());

      currentUser.value = user;
      _navigateByRole(user);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Алдаа', _getErrorMessage(e.code));
    } finally {
      isLoading.value = false;
    }
  }

  // Нэвтрэх
  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (currentUser.value != null) {
        _navigateByRole(currentUser.value!);
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Алдаа', _getErrorMessage(e.code));
    } finally {
      isLoading.value = false;
    }
  }

  // Гарах
  Future<void> logout() async {
    await _auth.signOut();
    currentUser.value = null;
    Get.offAll(() => const LoginScreen());
  }

  void _navigateByRole(UserModel user) {
    if (user.isAdmin) {
      Get.offAll(() => const AdminHomeScreen());
    } else {
      Get.offAll(() => const UserHomeScreen());
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Хэрэглэгч олдсонгүй';
      case 'wrong-password':
        return 'Нууц үг буруу байна';
      case 'email-already-in-use':
        return 'И-мэйл аль хэдийн бүртгэлтэй байна';
      case 'weak-password':
        return 'Нууц үг хэт богино байна (6+ тэмдэгт)';
      case 'invalid-email':
        return 'И-мэйл хаяг буруу байна';
      default:
        return 'Алдаа гарлаа: $code';
    }
  }
}