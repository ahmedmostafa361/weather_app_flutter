import 'package:flutter/material.dart';

import '../../../utils/app_colors.dart';
import '../../../utils/app_styles.dart';

class ForecastCard extends StatelessWidget {
  final String time;
  final IconData icon;
  final String temp;
  final bool isActive;
  final double width;

  const ForecastCard({
    super.key,
    required this.time,
    required this.icon,
    required this.temp,
    required this.isActive,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width * 0.24,
      padding: EdgeInsets.symmetric(vertical: width * 0.06),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.skyBlueDark
            : Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(width * 0.06),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            time,
            style: isActive
                ? AppTextStyle.bold14Primary.copyWith(
                    color: AppColors.textLight,
                  )
                : AppTextStyle.regular14Variant,
          ),

          const Spacer(),

          Icon(
            icon,
            color: isActive ? AppColors.textLight : AppColors.skyBlueDark,
            size: width * 0.08,
          ),

          const Spacer(),

          Text(
            temp,
            style: isActive
                ? AppTextStyle.bold18Main.copyWith(color: AppColors.textLight)
                : AppTextStyle.semi18Main,
          ),
        ],
      ),
    );
  }
}
