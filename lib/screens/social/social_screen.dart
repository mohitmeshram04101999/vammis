import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'dart:developer' as dev;

import '../../generated/assets.dart';
import '../../utils/app_common.dart';
import '../../utils/colors.dart';
import 'social_controller.dart';
import 'create_post_screen.dart';

class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      log('=== App Resumed - Refreshing Social Posts ===');
      // Get the controller from GetX if it exists
      if (Get.isRegistered<SocialController>()) {
        final controller = Get.find<SocialController>();
        controller.refreshData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SocialController>(
      init: SocialController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: appScreenBackgroundDark,
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              // Navigate to create post screen and wait for result
              final result = await Get.to(() => const CreatePostScreen());
              
              // Refresh data when returning from create post screen
              if (result == 'post_created') {
                log('=== Post Created Successfully - Refreshing Data ===');
                controller.refreshData();
              } else {
                log('=== Returning from Create Post Screen - Refreshing Data ===');
                controller.refreshData();
              }
            },
            backgroundColor: appColorPrimary,
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 28,
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Custom App Bar
                _buildAppBar(),
                
                // Social Feed
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      controller.refreshData();
                    },
                    color: appColorPrimary,
                    child: Obx(() {
                      print('=== Social Screen Rebuild ===');
                      print('Is Loading: ${controller.isLoading.value}');
                      print('Posts Count: ${controller.posts.length}');
                      print('Posts: ${controller.posts.map((p) => '${p.id}: ${p.title}').toList()}');
                      
                      if (controller.isLoading.value && controller.posts.isEmpty) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: appColorPrimary,
                          ),
                        );
                      }
                      
                      if (controller.posts.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                size: 64,
                                color: Colors.grey[600],
                              ),
                              16.height,
                              Text(
                                'No posts yet',
                                style: boldTextStyle(size: 18, color: Colors.grey[600]),
                              ),
                              8.height,
                              Text(
                                'Be the first to share something!',
                                style: secondaryTextStyle(size: 14, color: Colors.grey[500]),
                              ),
                              24.height,
                              // Debug buttons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      log('=== Manual Refresh Triggered ===');
                                      controller.refreshData();
                                    },
                                    child: Text('Refresh', style: boldTextStyle(color: Colors.white)),
                                  ),
                                  16.width,
                                  ElevatedButton(
                                    onPressed: () {
                                      log('=== Testing API with User ID 1 ===');
                                      controller.testApiWithDifferentUser();
                                    },
                                    child: Text('Test API', style: boldTextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }
                      
                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100), // Extra padding for FAB
                        itemCount: controller.posts.length + (controller.ads.length * 2), // Posts + Ads
                        itemBuilder: (context, index) {
                          // Insert ads between posts (every 3rd item)
                          if (index > 0 && index % 3 == 0 && (index ~/ 3) - 1 < controller.ads.length) {
                            final adIndex = (index ~/ 3) - 1;
                            return _buildAdCard(controller.ads[adIndex]);
                          }
                          
                          // Calculate post index
                          final postIndex = index - (index ~/ 3);
                          if (postIndex < controller.posts.length) {
                            return _buildPostCard(controller.posts[postIndex], controller);
                          }
                          
                          return const SizedBox.shrink();
                        },
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        border: Border(
          bottom: BorderSide(color: Colors.grey[700]!, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // App Logo/Title
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [appColorPrimary, appColorPrimary.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              12.width,
              Text(
                'StreamSocial',
                style: boldTextStyle(size: 20, color: Colors.white),
              ),
            ],
          ),
          
          const Spacer(),
          
          // Action Icons
          Row(
            children: [
              // Coming Soon Icon (moved from bottom nav)
              IconButton(
                onPressed: () {
                  toast('Coming Soon');
                },
                icon: const Icon(
                  Icons.campaign_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              
              // Notification Icon
              IconButton(
                onPressed: () {
                  toast('Notifications');
                },
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              
              // Search Icon
              IconButton(
                onPressed: () {
                  toast('Search');
                },
                icon: const Icon(
                  Icons.search,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(SocialPost post, SocialController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.grey[900],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Profile Picture
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(post.profileImage),
                ),
                12.width,
                
                // Username and Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.displayName,
                        style: boldTextStyle(size: 16, color: Colors.white),
                      ),
                      2.height,
                      Text(
                        post.timeAgo,
                        style: secondaryTextStyle(size: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                
                // More Options
                IconButton(
                  onPressed: () {
                    toast('More options');
                  },
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.grey,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          
          // Post Image
          Container(
            width: double.infinity,
            height: 300,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(post.postImage),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Post Actions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Action Buttons Row
                Row(
                  children: [
                    // Like Button
                    GestureDetector(
                      onTap: () => controller.toggleLike(post.id),
                      child: Row(
                        children: [
                          Icon(
                            post.isLiked ? Icons.favorite : Icons.favorite_border,
                            color: post.isLiked ? Colors.red : Colors.grey,
                            size: 24,
                          ),
                          8.width,
                          Text(
                            post.likes.toString(),
                            style: secondaryTextStyle(size: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    
                    24.width,
                    
                    // Comment Button
                    GestureDetector(
                      onTap: () => controller.commentOnPost(post.id),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline,
                            color: Colors.grey,
                            size: 24,
                          ),
                          8.width,
                          Text(
                            post.comments.toString(),
                            style: secondaryTextStyle(size: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    
                    24.width,
                    
                    // Share Button
                    GestureDetector(
                      onTap: () => controller.sharePost(post.id),
                      child: const Icon(
                        Icons.share_outlined,
                        color: Colors.grey,
                        size: 24,
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Donate Button
                    GestureDetector(
                      onTap: () => controller.donateToPost(post.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: appColorPrimary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: appColorPrimary, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite,
                              color: appColorPrimary,
                              size: 16,
                            ),
                            4.width,
                            Text(
                              'Donate ${post.donations}',
                              style: boldTextStyle(size: 12, color: appColorPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    8.width,
                    
                    // Bookmark Button
                    GestureDetector(
                      onTap: () => controller.toggleBookmark(post.id),
                      child: Icon(
                        post.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: post.isBookmarked ? appColorPrimary : Colors.grey,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                
                12.height,
                
                // Caption
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${post.displayName} ',
                        style: boldTextStyle(size: 14, color: Colors.white),
                      ),
                      TextSpan(
                        text: post.caption,
                        style: primaryTextStyle(size: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                
                // Hashtags
                if (post.hashtags.isNotEmpty) ...[
                  4.height,
                  Text(
                    post.hashtags,
                    style: primaryTextStyle(size: 14, color: appColorPrimary),
                  ),
                ],
                
                8.height,
                
                // View Comments
                Text(
                  'View all ${post.comments} comments',
                  style: secondaryTextStyle(size: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdCard(SocialAd ad) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appColorPrimary.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ad Header
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: appColorPrimary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'SPONSORED',
                    style: boldTextStyle(size: 10, color: appColorPrimary),
                  ),
                ),
                8.width,
                const Spacer(),
                const Icon(
                  Icons.info_outline,
                  color: Colors.grey,
                  size: 16,
                ),
              ],
            ),
          ),
          
          // Ad Image
          Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(ad.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Ad Content
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ad.title,
                  style: boldTextStyle(size: 16, color: Colors.white),
                ),
                4.height,
                Text(
                  ad.description,
                  style: secondaryTextStyle(size: 14, color: Colors.grey),
                ),
                12.height,
                Container(
                  width: double.infinity,
                  height: 40,
                  decoration: BoxDecoration(
                    color: appColorPrimary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      ad.actionText,
                      style: boldTextStyle(size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
