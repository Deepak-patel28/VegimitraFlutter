import 'package:flutter/material.dart';

import '../../data/models/user_type_model.dart';

class UserTypeCard extends StatelessWidget {
  final UserTypeModel userType;
  final bool isSelected;
  final VoidCallback onTap;

  const UserTypeCard({
    super.key,
    required this.userType,
    required this.isSelected,
    required this.onTap,
  });

  IconData get iconData {
    switch (userType.icon.toLowerCase()) {
      case 'store':
      case 'storefront':
      case 'retailer':
        return Icons.storefront_rounded;

      case 'warehouse':
      case 'wholesaler':
        return Icons.warehouse_rounded;

      case 'shopping_cart':
      case 'customer':
        return Icons.shopping_cart_rounded;

      case 'local_shipping':
      case 'distributor':
        return Icons.local_shipping_rounded;

      default:
        return Icons.eco_rounded;
    }
  }

  Color get iconColor {
    switch (userType.code.toUpperCase()) {
      case 'RETAILER':
        return const Color(0xFF2E7D32);

      case 'WHOLESALER':
        return const Color(0xFFFF9800);

      case 'CUSTOMER':
        return const Color(0xFF43A047);

      case 'DISTRIBUTOR':
        return const Color(0xFF1565C0);

      default:
        return const Color(0xFF2E7D32);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2E7D32)
                : const Color(0xFFE8E8E8),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(iconData, size: 38, color: iconColor),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userType.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF124D2A),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    userType.description,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color.fromARGB(255, 168, 102, 2),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? const Color(0xFF2E7D32)
                  : const Color(0xFFB0B5BA),
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
