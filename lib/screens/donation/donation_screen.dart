import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../generated/assets.dart';
import '../../utils/app_common.dart';
import '../../utils/colors.dart';
import 'donation_controller.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DonationController>(
      init: DonationController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: appScreenBackgroundDark,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Section
                  _buildHeader(context),
                  24.height,
                  
                  // Progress Section
                  _buildProgressSection(controller),
                  24.height,
                  
                  // Donation Amount Section
                  _buildDonationAmountSection(controller),
                  24.height,
                  
                  // Donation Options
                  _buildDonationOptions(controller),
                  24.height,
                  
                  // Recent Donations
                  _buildRecentDonations(controller),
                  24.height,
                  
                  // Donate Button
                  _buildDonateButton(controller),
                  24.height,
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomNavigationBar(),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            ),
            Text(
              'Support Our Mission',
              style: boldTextStyle(size: 24, color: Colors.white),
            ).expand(),
            // Share button
            IconButton(
              onPressed: () {
                // Add share functionality
                toast('Share this campaign');
              },
              icon: const Icon(Icons.share, color: Colors.white),
            ),
          ],
        ),
        16.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                appColorPrimary.withOpacity(0.8),
                appColorPrimary.withOpacity(0.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  16.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Help Us Grow',
                          style: boldTextStyle(size: 28, color: Colors.white),
                        ),
                        8.height,
                        Text(
                          'Your support helps us create amazing content and improve our platform for everyone.',
                          style: secondaryTextStyle(size: 16, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection(DonationController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: appColorPrimary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.trending_up,
                      color: appColorPrimary,
                      size: 20,
                    ),
                  ),
                  12.width,
                  Text(
                    'Fundraising Progress',
                    style: boldTextStyle(size: 18, color: Colors.white),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: appColorPrimary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${controller.raisedAmount}%',
                  style: boldTextStyle(size: 18, color: appColorPrimary),
                ),
              ),
            ],
          ),
          16.height,
          LinearProgressIndicator(
            value: controller.raisedAmount / 100,
            backgroundColor: Colors.grey[700],
            valueColor: AlwaysStoppedAnimation<Color>(appColorPrimary),
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
          16.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.attach_money,
                    color: Colors.white,
                    size: 20,
                  ),
                  8.width,
                  Text(
                    '\$${controller.currentRaised.value.toStringAsFixed(0)} raised',
                    style: boldTextStyle(size: 16, color: Colors.white),
                  ),
                ],
              ),
              Text(
                'of \$${controller.targetAmount.value.toStringAsFixed(0)} goal',
                style: secondaryTextStyle(size: 14, color: Colors.grey),
              ),
            ],
          ),
          12.height,
          Row(
            children: [
              const Icon(
                Icons.people,
                color: Colors.grey,
                size: 18,
              ),
              8.width,
              Text(
                '${controller.donorCount.value} donors',
                style: secondaryTextStyle(size: 14, color: Colors.grey),
              ),
              16.width,
              const Icon(
                Icons.schedule,
                color: Colors.grey,
                size: 18,
              ),
              8.width,
              Text(
                '30 days left',
                style: secondaryTextStyle(size: 14, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDonationAmountSection(DonationController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Amount',
          style: boldTextStyle(size: 18, color: Colors.white),
        ),
        16.height,
        Obx(() => Wrap(
          spacing: 12,
          runSpacing: 12,
          children: controller.presetAmounts.map((amount) {
            final isSelected = controller.selectedAmount.value == amount;
            return GestureDetector(
              onTap: () => controller.selectAmount(amount),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? appColorPrimary : Colors.grey[900],
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected ? appColorPrimary : Colors.grey[700]!,
                  ),
                ),
                child: Text(
                  '\$${amount.toStringAsFixed(0)}',
                  style: boldTextStyle(
                    size: 16,
                    color: isSelected ? Colors.white : Colors.white,
                  ),
                ),
              ),
            );
          }).toList(),
        )),
        16.height,
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[700]!),
          ),
          child: TextField(
            controller: controller.customAmountController,
            keyboardType: TextInputType.number,
            style: primaryTextStyle(size: 16, color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter custom amount',
              hintStyle: secondaryTextStyle(size: 16, color: Colors.grey),
              border: InputBorder.none,
              prefixText: '\$ ',
              prefixStyle: primaryTextStyle(size: 16, color: Colors.white),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                controller.selectAmount(double.tryParse(value) ?? 0);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDonationOptions(DonationController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Donation Options',
          style: boldTextStyle(size: 18, color: Colors.white),
        ),
        16.height,
        Obx(() => Column(
          children: [
            _buildOptionTile(
              icon: Icons.favorite,
              title: 'One-time Donation',
              subtitle: 'Make a single contribution',
              isSelected: controller.donationType.value == 'one-time',
              onTap: () => controller.setDonationType('one-time'),
            ),
            12.height,
            _buildOptionTile(
              icon: Icons.repeat,
              title: 'Monthly Donation',
              subtitle: 'Support us every month',
              isSelected: controller.donationType.value == 'monthly',
              onTap: () => controller.setDonationType('monthly'),
            ),
            12.height,
            _buildOptionTile(
              icon: Icons.celebration,
              title: 'Special Occasion',
              subtitle: 'Celebrate with us',
              isSelected: controller.donationType.value == 'special',
              onTap: () => controller.setDonationType('special'),
            ),
          ],
        )),
      ],
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? appColorPrimary.withOpacity(0.1) : Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? appColorPrimary : Colors.grey[700]!,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? appColorPrimary : Colors.grey,
              size: 24,
            ),
            16.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: boldTextStyle(
                      size: 16,
                      color: isSelected ? appColorPrimary : Colors.white,
                    ),
                  ),
                  4.height,
                  Text(
                    subtitle,
                    style: secondaryTextStyle(size: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: appColorPrimary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDonations(DonationController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Donations',
          style: boldTextStyle(size: 18, color: Colors.white),
        ),
        16.height,
        Obx(() => ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.recentDonations.length,
          itemBuilder: (context, index) {
            final donation = controller.recentDonations[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[700]!),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: appColorPrimary.withOpacity(0.2),
                    child: Text(
                      donation['name'][0].toUpperCase(),
                      style: boldTextStyle(size: 16, color: appColorPrimary),
                    ),
                  ),
                  12.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          donation['name'],
                          style: boldTextStyle(size: 14, color: Colors.white),
                        ),
                        Text(
                          donation['time'],
                          style: secondaryTextStyle(size: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${donation['amount'].toStringAsFixed(0)}',
                    style: boldTextStyle(size: 16, color: appColorPrimary),
                  ),
                ],
              ),
            );
          },
        )),
      ],
    );
  }

  Widget _buildDonateButton(DonationController controller) {
    return Obx(() => Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [appColorPrimary, appColorPrimary.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: ElevatedButton(
        onPressed: controller.selectedAmount.value > 0
            ? () => controller.processDonation()
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: controller.isProcessing.value
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 20,
                  ),
                  8.width,
                  Text(
                    'Donate \$${controller.selectedAmount.value.toStringAsFixed(0)}',
                    style: boldTextStyle(size: 18, color: Colors.white),
                  ),
                ],
              ),
      ),
    ));
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        border: Border(
          top: BorderSide(color: Colors.grey[700]!, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomNavItem(
            icon: Icons.home,
            label: 'Home',
            isSelected: false,
            onTap: () => Get.back(),
          ),
          _buildBottomNavItem(
            icon: Icons.favorite,
            label: 'Campaigns',
            isSelected: true,
            onTap: () {},
          ),
          _buildBottomNavItem(
            icon: Icons.people,
            label: 'Community',
            isSelected: false,
            onTap: () {},
          ),
          _buildBottomNavItem(
            icon: Icons.notifications,
            label: 'Updates',
            isSelected: false,
            onTap: () {},
          ),
          _buildBottomNavItem(
            icon: Icons.person,
            label: 'Profile',
            isSelected: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? appColorPrimary.withOpacity(0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? appColorPrimary : Colors.grey,
                size: 24,
              ),
            ),
            4.height,
            Text(
              label,
              style: TextStyle(
                color: isSelected ? appColorPrimary : Colors.grey,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
