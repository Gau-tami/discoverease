// lib/ui_constants.dart
import 'package:flutter/material.dart';
import 'theme.dart';

final BoxDecoration sectionDecoration = BoxDecoration(
  color: AppColors.surfaceAlt,
  borderRadius: BorderRadius.circular(22),
  boxShadow: AppShadows.soft,
);

final BoxDecoration cardDecoration = BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.circular(AppRadii.card),
  boxShadow: AppShadows.heavy,
);
