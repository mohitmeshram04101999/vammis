import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../utils/app_common.dart';

class DonationController extends GetxController {
  // Observable variables
  final RxDouble selectedAmount = 0.0.obs;
  final RxDouble currentRaised = 2500.0.obs;
  final RxDouble targetAmount = 10000.0.obs;
  final RxInt donorCount = 47.obs;
  final RxString donationType = 'one-time'.obs;
  final RxBool isProcessing = false.obs;
  
  // Calculated properties
  double get raisedAmount => (currentRaised.value / targetAmount.value) * 100;
  
  // Controllers
  final TextEditingController customAmountController = TextEditingController();
  
  // Preset donation amounts
  final List<double> presetAmounts = [10, 25, 50, 100, 250, 500];
  
  // Recent donations data
  final RxList<Map<String, dynamic>> recentDonations = <Map<String, dynamic>>[
    {
      'name': 'Sarah M.',
      'amount': 50.0,
      'time': '2 hours ago',
    },
    {
      'name': 'John D.',
      'amount': 100.0,
      'time': '5 hours ago',
    },
    {
      'name': 'Emma L.',
      'amount': 25.0,
      'time': '1 day ago',
    },
    {
      'name': 'Mike R.',
      'amount': 200.0,
      'time': '2 days ago',
    },
    {
      'name': 'Lisa K.',
      'amount': 75.0,
      'time': '3 days ago',
    },
  ].obs;
  
  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }
  
  @override
  void onClose() {
    customAmountController.dispose();
    super.onClose();
  }
  
  void _initializeData() {
    // Initialize with some sample data
    _updateProgress();
  }
  
  void selectAmount(double amount) {
    selectedAmount.value = amount;
    customAmountController.text = amount > 0 ? amount.toStringAsFixed(0) : '';
  }
  
  void setDonationType(String type) {
    donationType.value = type;
  }
  
  void _updateProgress() {
    final raisedPercentage = (currentRaised.value / targetAmount.value) * 100;
    // This would be calculated based on currentRaised and targetAmount
    // For now, we'll use a simple calculation
  }
  
  Future<void> processDonation() async {
    if (selectedAmount.value <= 0) {
      toast('Please select a donation amount');
      return;
    }
    
    isProcessing.value = true;
    
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      // Update the raised amount
      currentRaised.value += selectedAmount.value;
      donorCount.value += 1;
      
      // Add to recent donations
      recentDonations.insert(0, {
        'name': 'You',
        'amount': selectedAmount.value,
        'time': 'Just now',
      });
      
      // Show success message
      toast('Thank you for your donation!');
      
      // Reset selection
      selectedAmount.value = 0;
      customAmountController.clear();
      
    } catch (e) {
      toast('Donation failed. Please try again.');
      log('Donation error: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  
  void showDonationSuccess() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 28,
            ),
            12.width,
            Text(
              'Thank You!',
              style: boldTextStyle(size: 20, color: Colors.white),
            ),
          ],
        ),
        content: Text(
          'Your donation has been processed successfully. We appreciate your support!',
          style: primaryTextStyle(size: 16, color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Continue',
              style: boldTextStyle(size: 16, color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }
}
