import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFFF6B35);
  static const secondary = Color(0xFF2C3E50);
  static const background = Color(0xFFF8F9FA);
  static const white = Color(0xFFFFFFFF);
  static const grey = Color(0xFF9E9E9E);
  static const lightGrey = Color(0xFFF0F0F0);
  static const success = Color(0xFF27AE60);
  static const error = Color(0xFFE74C3C);
  static const warning = Color(0xFFF39C12);
}

class AppStrings {
  static const appName = 'RestaurantApp';
  static const login = 'Нэвтрэх';
  static const register = 'Бүртгүүлэх';
  static const email = 'И-мэйл';
  static const password = 'Нууц үг';
  static const name = 'Нэр';
  static const phone = 'Утасны дугаар';
  static const logout = 'Гарах';

  // Admin
  static const adminPanel = 'Админ самбар';
  static const addRestaurant = 'Ресторан нэмэх';
  static const editRestaurant = 'Ресторан засах';
  static const addMenu = 'Меню нэмэх';
  static const editMenu = 'Меню засах';
  static const restaurantName = 'Рестораны нэр';
  static const address = 'Хаяг';
  static const openTime = 'Нээх цаг';
  static const closeTime = 'Хаах цаг';

  // User
  static const restaurants = 'Рестораны жагсаалт';
  static const menu = 'Меню';
  static const order = 'Захиалга';
  static const myOrders = 'Миний захиалгууд';
  static const addToCart = 'Сагсанд нэмэх';
  static const checkout = 'Захиалах';
  static const cart = 'Сагс';

  // Order status
  static const pending = 'Хүлээгдэж буй';
  static const confirmed = 'Баталгаажсан';
  static const preparing = 'Бэлтгэгдэж буй';
  static const delivered = 'Хүргэгдсэн';
  static const cancelled = 'Цуцлагдсан';
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.secondary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.secondary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}