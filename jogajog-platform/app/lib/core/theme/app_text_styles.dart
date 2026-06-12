import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  static const display = TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: AppColors.text,
      height: 1.15);
  static const title = TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
      height: 1.2);
  static const section = TextStyle(
      fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text);
  static const body = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.text,
      height: 1.45);
  static const muted = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: AppColors.mutedText,
      height: 1.35);
  static const button = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
}
