import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'components/reel_item_widget.dart';
import 'reels_controller.dart';
import 'upload_reel_screen.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  late PageController _pageController;
  late ReelsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(ReelsController());
    _pageController = PageController(initialPage: 0);

    // Set system UI overlay style for full screen experience
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _pageController.dispose();
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Get.delete<ReelsController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.red),
              ),
              onPressed: () {
                //add reels from hear
                Get.to(() => const UploadReelScreen());
              },
              icon: Icon(Icons.add)),
          SizedBox(
            width: 15,
          )
        ],
      ),
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: Obx(() {
        if (_controller.isLoading.value) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          );
        }

        return PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          itemCount: _controller.reels.length,
          onPageChanged: (index) {
            _controller.onReelChanged(index);
          },
          itemBuilder: (context, index) {
            return ReelItemWidget(
              reel: _controller.reels[index],
              index: index,
              controller: _controller,
            );
          },
        );
      }),
    );
  }
}
