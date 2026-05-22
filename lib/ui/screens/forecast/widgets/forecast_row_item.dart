import 'package:flutter/material.dart';

import '../../../../utils/app_colors.dart';
import '../../../../utils/app_styles.dart';

class ForecastRowItem extends StatelessWidget {
  final String day;
  final String status;
  final String highTemp;
  final String lowTemp;
  final IconData icon;
  final Color iconColor;
  final Color avatarBg;
  final double width;
  final double height;

  const ForecastRowItem({
    super.key,
    required this.day,
    required this.status,
    required this.highTemp,
    required this.lowTemp,
    required this.icon,
    required this.iconColor,
    required this.avatarBg,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(width * 0.05),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(width * 0.05),
        border: Border.all(color: AppColors.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: width * 0.14,
                height: width * 0.14,
                decoration: BoxDecoration(
                  color: avatarBg,
                  borderRadius: BorderRadius.circular(width * 0.05),
                ),
                child: Icon(icon, color: iconColor, size: width * 0.065),
              ),

              SizedBox(width: width * 0.04),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day,
                    style: AppTextStyle.semi20Main.copyWith(fontSize: 18),
                  ),

                  SizedBox(height: height * 0.004),

                  Text(status, style: AppTextStyle.regular14Muted),
                ],
              ),
            ],
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                highTemp,
                style: AppTextStyle.semi20Main.copyWith(fontSize: 18),
              ),

              SizedBox(height: height * 0.004),

              Text(
                lowTemp,
                style: AppTextStyle.bold12Outline.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
