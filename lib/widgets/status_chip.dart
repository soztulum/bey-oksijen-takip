import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String text;
  final Color color;
  final Color backgroundColor;

  const StatusChip({
    super.key,
    required this.text,
    required this.color,
    required this.backgroundColor,
  });

  factory StatusChip.success(String text) {
    return StatusChip(
      text: text,
      color: AppColors.green,
      backgroundColor: AppColors.greenSoft,
    );
  }

  factory StatusChip.danger(String text) {
    return StatusChip(
      text: text,
      color: AppColors.red,
      backgroundColor: AppColors.redSoft,
    );
  }

  factory StatusChip.warning(String text) {
    return StatusChip(
      text: text,
      color: AppColors.orange,
      backgroundColor: AppColors.orangeSoft,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}