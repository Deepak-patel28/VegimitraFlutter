import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegimitra_app/core/theme/app_colors.dart';
import 'package:vegimitra_app/screens/dashboard_screen.dart';
import 'package:vegimitra_app/services/account_context_service.dart';

import '../providers/user_type_provider.dart';
import '../widgets/user_type_card.dart';
import '../../data/models/user_type_model.dart';

class UserTypeScreen extends ConsumerStatefulWidget {
  const UserTypeScreen({super.key});

  @override
  ConsumerState<UserTypeScreen> createState() => _UserTypeScreenState();
}

class _UserTypeScreenState extends ConsumerState<UserTypeScreen> {
  int? selectedUserTypeId;

  @override
  Widget build(BuildContext context) {
    final userTypesAsync = ref.watch(userTypesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FCF7),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    const SizedBox(height: 20),

                    _buildHeroSection(),

                    const SizedBox(height: 28),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Welcome to Vegi',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          'M',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary,
                          ),
                        ),
                        Text(
                          'itra',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'How would you like to join?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Choose your account type to get started',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF757575)),
                    ),

                    const SizedBox(height: 24),

                    // API data
                    userTypesAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CircularProgressIndicator(
                          color: Color(0xFF2E7D32),
                        ),
                      ),

                      error: (error, stackTrace) => _buildError(),

                      data: (userTypes) {
                        if (userTypes.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(30),
                            child: Text(
                              'No account types available.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }

                        return Column(
                          children: userTypes.map((userType) {
                            return UserTypeCard(
                              userType: userType,
                              isSelected: selectedUserTypeId == userType.id,
                              onTap: () {
                                setState(() {
                                  selectedUserTypeId = userType.id;
                                });
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),

            // Continue button
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed:
                      userTypesAsync.hasValue && selectedUserTypeId != null
                      ? () => _continueNext(userTypesAsync.value!)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF07832F),
                    disabledBackgroundColor: const Color(0xFFBDBDBD),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 3,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hero banner
  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE6F5E5), Color(0xFFF4FAED)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 10,
            child: Icon(
              Icons.eco_rounded,
              size: 50,
              color: Colors.green.withValues(alpha: 0.15),
            ),
          ),

          Positioned(
            right: 10,
            bottom: 10,
            child: Icon(
              Icons.eco_rounded,
              size: 70,
              color: Colors.green.withValues(alpha: 0.15),
            ),
          ),

          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('🥬  🍅  🥕  🍋', style: TextStyle(fontSize: 45)),
                SizedBox(height: 12),
                Text(
                  'Fresh from farm to your doorstep',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF276738),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Error state
  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 50, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'Unable to load account types',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Please check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              ref.read(userTypeRepositoryProvider).clearCache();
              ref.invalidate(userTypesProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // Continue action
  Future<void> _continueNext(List<UserTypeModel> userTypes) async {
    if (selectedUserTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account type.')),
      );
      return;
    }

    final selected = userTypes.firstWhere(
      (item) => item.id == selectedUserTypeId,
    );

    await AccountContextService.saveAccountType(
      userTypeId: selected.id,
      userTypeName: selected.name,
      userTypeCode: selected.code,
      minOrderPrice: selected.minOrderPrice,
    );

    if (!mounted) return;

    // Navigate to Dashboard
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const DashboardScreen()),
    );

    // Next step:
    // Navigate to registration screen
    // using the selected user type.
  }
}
