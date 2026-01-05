import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF2F6BFF);
  static const background = Color(0xFFF7FBFA);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF0F172A);
  static const muted = Color(0xFF647488);
  static const border = Color(0xFFE2E8F0);
  static const danger = Color(0xFFEF4444);
}

class AppTextStyles {
  static const title = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.text);
  static const section = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.text);
  static const body = TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.text);
}