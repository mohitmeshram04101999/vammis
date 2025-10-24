import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../network/core_api.dart';
import '../../utils/app_common.dart';

class SocialController extends GetxController {
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxList<SocialPost> posts = <SocialPost>[].obs;
  final RxList<SocialAd> ads = <SocialAd>[].obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMoreData = true.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  @override
  void onReady() {
    super.onReady();
    // Refresh data when controller is ready
    log('=== SocialController Ready - Refreshing Data ===');
    refreshData();
    
    // Test with user ID 1 to see if there are any posts
    testApiWithDifferentUser();
  }

  void _initializeData() {
    // Load real data from API
    loadPosts();
    _loadAds();
  }

  Future<void> refreshData() async {
    // Public method for refreshing data
    await loadPosts();
    _loadAds();
  }

  // Test method to check if API works with different user ID
  Future<void> testApiWithDifferentUser() async {
    try {
      log('=== Testing API with User ID 1 (same as main call) ===');
      final CoreServiceApis coreApi = CoreServiceApis();
      final response = await coreApi.getSocialPosts(
        page: 1,
        perPage: 10,
        userId: 1, // Test with user ID 1
      );
      
      log('=== Test API Response ===');
      log('Response: $response');
      log('Success: ${response['success']}');
      log('Data type: ${response['data'].runtimeType}');
      
      if (response['success'] == true) {
        if (response['data'] is Map) {
          final Map<String, dynamic> dataMap = response['data'];
          final List<dynamic> postsData = dataMap['posts'] ?? [];
          log('Found ${postsData.length} posts for user ID 1 (new structure)');
          log('Pagination: ${dataMap['pagination']}');
          for (int i = 0; i < postsData.length; i++) {
            log('Post $i: ${postsData[i]}');
          }
        } else if (response['data'] is List) {
          final List<dynamic> postsData = response['data'];
          log('Found ${postsData.length} posts for user ID 1 (old structure)');
          for (int i = 0; i < postsData.length; i++) {
            log('Post $i: ${postsData[i]}');
          }
        }
      }
    } catch (e) {
      log('Test API error: $e');
    }
  }

  Future<void> loadPosts({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
        hasMoreData.value = true;
        posts.clear();
      }

      if (!hasMoreData.value) return;

      isLoading.value = true;

      log('=== Loading Social Posts ===');
      log('Page: ${currentPage.value}');
      log('Actual User ID: ${loginUserData.value.id}');
      log('Using User ID: 1 (for testing)');
      log('User Name: ${loginUserData.value.firstName} ${loginUserData.value.lastName}');
      log('User Email: ${loginUserData.value.email}');

      // Load real data from API
      final CoreServiceApis coreApi = CoreServiceApis();
      final response = await coreApi.getSocialPosts(
        page: currentPage.value,
        perPage: 10,
        userId: 1, // Set to user ID 1 by default for testing
      );

      log('=== Processing API Response ===');
      log('Response type: ${response.runtimeType}');
      log('Response keys: ${response.keys.toList()}');
      log('Success value: ${response['success']}');
      log('Data type: ${response['data'].runtimeType}');
      log('Data keys: ${response['data'] is Map ? (response['data'] as Map).keys.toList() : 'Not a map'}');

      // Check if response has the new structure with pagination and posts
      List<dynamic> postsData = [];
      if (response['success'] == true && response['data'] is Map) {
        final Map<String, dynamic> dataMap = response['data'];
        postsData = dataMap['posts'] ?? [];
        log('Found ${postsData.length} posts in new structure');
        log('Pagination info: ${dataMap['pagination']}');
      } else if (response['success'] == true && response['data'] is List) {
        // Fallback for old structure
        postsData = response['data'];
        log('Found ${postsData.length} posts in old structure');
      } else {
        log('No posts found or invalid response structure');
        postsData = [];
      }
        
      log('=== Converting Posts Data ===');
      final List<SocialPost> newPosts = [];
      for (int i = 0; i < postsData.length; i++) {
          try {
            log('Converting post $i: ${postsData[i]}');
            final post = SocialPost.fromJson(postsData[i]);
            newPosts.add(post);
            log('Successfully converted post $i: ${post.title}');
          } catch (e) {
            log('Error converting post $i: $e');
          }
        }

        log('Successfully converted ${newPosts.length} posts');

        if (currentPage.value == 1) {
          posts.clear();
          log('Cleared existing posts');
        }
        
        posts.addAll(newPosts);
        posts.refresh();
        
        log('=== Posts List Updated ===');
        log('Total posts in list: ${posts.length}');
        log('Posts list: ${posts.map((p) => '${p.id}: ${p.title}').toList()}');
        
        // Update pagination based on API response
        if (response['data'] is Map) {
          final Map<String, dynamic> dataMap = response['data'];
          final Map<String, dynamic> pagination = dataMap['pagination'] ?? {};
          hasMoreData.value = pagination['has_next_page'] ?? false;
          log('Pagination - Has next page: ${hasMoreData.value}');
          log('Pagination - Total posts: ${pagination['total_posts']}');
          log('Pagination - Current page: ${pagination['current_page']}');
        } else {
          // Fallback for old structure
          hasMoreData.value = newPosts.length >= 10;
        }
        
        currentPage.value++;
        
        log('Has more data: ${hasMoreData.value}');
        log('Next page: ${currentPage.value}');
        
        // Fallback to sample data if no posts found
        if (posts.isEmpty) {
          log('No posts found, loading sample posts as fallback');
          _loadSamplePosts();
        }
    } catch (e) {
      log('=== loadPosts Error ===');
      log('Error: $e');
      log('Stack trace: ${StackTrace.current}');
      
      // Fallback to sample data if API fails
      if (posts.isEmpty) {
        log('Loading sample posts as fallback due to error');
        _loadSamplePosts();
      }
    } finally {
      isLoading.value = false;
      log('=== loadPosts completed ===');
    }
  }

  Future<void> loadMorePosts() async {
    if (!hasMoreData.value || isLoading.value) return;
    await loadPosts();
  }

  void _loadSamplePosts() {
    log('=== Loading Sample Posts ===');
    posts.value = [
      SocialPost(
        id: 1,
        userId: 1,
        title: 'Sample Post 1',
        caption: 'This is a sample post for testing purposes',
        hashtags: '#sample #test',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        timeAgo: '2 hours ago',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-14b5e4b4b6b0?w=400&h=300&fit=crop',
        firstName: 'John',
        lastName: 'Doe',
        likes: 15,
        comments: 3,
        shares: 2,
        donations: 0,
        isLiked: false,
        isBookmarked: false,
      ),
      SocialPost(
        id: 2,
        userId: 2,
        title: 'Sample Post 2',
        caption: 'Another sample post with different content',
        hashtags: '#flutter #dart',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)).toIso8601String(),
        timeAgo: '4 hours ago',
        imageUrl: 'https://images.unsplash.com/photo-1518709268805-4e9042af2176?w=400&h=300&fit=crop',
        firstName: 'Jane',
        lastName: 'Smith',
        likes: 8,
        comments: 1,
        shares: 0,
        donations: 5,
        isLiked: true,
        isBookmarked: true,
      ),
    ];
    posts.refresh();
    log('Sample posts loaded: ${posts.length}');
  }

  void _loadAds() {
    ads.value = [
      SocialAd(
        id: 1,
        title: 'Premium Subscription',
        description: 'Get unlimited access to all features',
        imageUrl: 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=400&h=200&fit=crop',
        actionText: 'Subscribe Now',
        actionUrl: 'https://example.com/subscribe',
      ),
      SocialAd(
        id: 2,
        title: 'New Movie Release',
        description: 'Check out the latest blockbuster',
        imageUrl: 'https://images.unsplash.com/photo-1489599800075-2a4b3b3b3b3b?w=400&h=200&fit=crop',
        actionText: 'Watch Now',
        actionUrl: 'https://example.com/movie',
      ),
    ];
    ads.refresh();
  }

  // Post interaction methods
  void toggleLike(int postId) {
    final postIndex = posts.indexWhere((post) => post.id == postId);
    if (postIndex != -1) {
      final post = posts[postIndex];
      post.isLiked = !post.isLiked;
      post.likes += post.isLiked ? 1 : -1;
      posts.refresh();
    }
  }

  void commentOnPost(int postId) {
    // TODO: Implement comment functionality
    toast('Comment feature coming soon!');
  }

  void sharePost(int postId) {
    // TODO: Implement share functionality
    toast('Share feature coming soon!');
  }

  void donateToPost(int postId) {
    // TODO: Implement donation functionality
    toast('Donation feature coming soon!');
  }

  void toggleBookmark(int postId) {
    final postIndex = posts.indexWhere((post) => post.id == postId);
    if (postIndex != -1) {
      final post = posts[postIndex];
      post.isBookmarked = !post.isBookmarked;
      posts.refresh();
    }
  }

  // Create post method
  Future<bool> createPost({
    required String caption,
    String? imagePath,
    String? title,
    String? hashtags,
  }) async {
    try {
      isLoading.value = true;
      
      log('=== Creating Social Post ===');
      log('Caption: $caption');
      log('Image Path: $imagePath');
      log('Title: $title');
      log('Hashtags: $hashtags');
      log('User ID: ${loginUserData.value.id}');
      
      // Prepare request data
      final request = {
        'user_id': loginUserData.value.id.toString(),
        'title': title ?? 'Social Post',
        'caption': caption,
        'hashtags': hashtags ?? '',
      };
      
      log('Request data: $request');
      
      // Prepare files if image is provided
      List<File>? files;
      if (imagePath != null && imagePath.isNotEmpty) {
        files = [File(imagePath)];
        log('Image file added: ${files.first.path}');
      }
      
      // Make API call
      final CoreServiceApis coreApi = CoreServiceApis();
      log('Making API call to create social post...');
      
      final response = await coreApi.createSocialPost(
        request: request,
        files: files,
      );
      
      log('API Response received:');
      log('Status: ${response.status}');
      log('Message: ${response.message}');
      
      if (response.status == true) {
        // Create a new post object for local display
        final newPost = SocialPost(
          id: posts.length + 1,
          userId: loginUserData.value.id,
          title: title ?? 'Social Post',
          caption: caption,
          imagePath: imagePath,
          hashtags: hashtags ?? '',
          createdAt: DateTime.now().toIso8601String(),
          firstName: loginUserData.value.firstName.isNotEmpty 
              ? loginUserData.value.firstName 
              : 'You',
          lastName: loginUserData.value.lastName,
          likes: 0,
          comments: 0,
          shares: 0,
          donations: 0,
          timeAgo: 'Just now',
          isLiked: false,
          isBookmarked: false,
        );
        
        // Add to the beginning of the posts list
        posts.insert(0, newPost);
        posts.refresh();
        
        toast(response.message.isNotEmpty ? response.message : 'Post created successfully!');
        log('Post created successfully and added to local list');
        return true;
      } else {
        log('API returned error: ${response.message}');
        toast(response.message.isNotEmpty ? response.message : 'Failed to create post');
        return false;
      }
    } catch (e) {
      log('=== createPost Error ===');
      log('Error type: ${e.runtimeType}');
      log('Error message: $e');
      log('Stack trace: ${StackTrace.current}');
      
      // Check if it's a 404 error and provide fallback
      if (e.toString().contains('404') || e.toString().contains('could not be found')) {
        log('404 Error: API endpoint not found, using fallback method');
        return _createPostFallback(caption, imagePath, title, hashtags);
      }
      
      String errorMessage = 'Failed to create post';
      
      // Handle specific error types
      if (e.toString().contains('401')) {
        errorMessage = 'Authentication failed (401). Please login again.';
        log('401 Error: Authentication failed');
      } else if (e.toString().contains('500')) {
        errorMessage = 'Server error (500). Please try again later.';
        log('500 Error: Server error');
      } else if (e.toString().contains('SocketException')) {
        errorMessage = 'No internet connection. Please check your network.';
        log('SocketException: No internet connection');
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Request timeout. Please try again.';
        log('TimeoutException: Request timeout');
      } else if (e.toString().contains('FormatException')) {
        errorMessage = 'Invalid response format from server.';
        log('FormatException: Invalid response format');
      }
      
      toast(errorMessage);
      return false;
    } finally {
      isLoading.value = false;
      log('=== createPost completed ===');
    }
  }

  // Fallback method for creating posts locally when API is not available
  Future<bool> _createPostFallback(
    String caption,
    String? imagePath,
    String? title,
    String? hashtags,
  ) async {
    try {
      log('=== Using Fallback Method for Post Creation ===');
      
      // Create a new post object for local display
      final newPost = SocialPost(
        id: posts.length + 1,
        userId: loginUserData.value.id,
        title: title ?? 'Social Post',
        caption: caption,
        imagePath: imagePath,
        hashtags: hashtags ?? '',
        createdAt: DateTime.now().toIso8601String(),
        firstName: loginUserData.value.firstName.isNotEmpty 
            ? loginUserData.value.firstName 
            : 'You',
        lastName: loginUserData.value.lastName,
        likes: 0,
        comments: 0,
        shares: 0,
        donations: 0,
        timeAgo: 'Just now',
        isLiked: false,
        isBookmarked: false,
      );
      
      log('Created new post object with ID: ${newPost.id}');
      
      // Add to the beginning of the posts list
      posts.insert(0, newPost);
      posts.refresh();
      
      log('Post added to local list. Total posts: ${posts.length}');
      
      toast('Post created locally (API not available)');
      log('=== Fallback method completed successfully ===');
      return true;
    } catch (e) {
      log('=== Fallback method error ===');
      log('Error: $e');
      log('Stack trace: ${StackTrace.current}');
      toast('Failed to create post even with fallback method');
      return false;
    }
  }
}

// Social Post Model
class SocialPost {
  final int id;
  final int userId;
  final String title;
  final String caption;
  final String? imagePath;
  final String? imageUrl;
  final String hashtags;
  final String createdAt;
  final String? username;
  final String? firstName;
  final String? lastName;
  int likes;
  final int comments;
  int shares;
  int donations;
  final String timeAgo;
  bool isLiked;
  bool isBookmarked;

  SocialPost({
    required this.id,
    required this.userId,
    required this.title,
    required this.caption,
    required this.hashtags,
    required this.createdAt,
    required this.timeAgo,
    this.imagePath,
    this.imageUrl,
    this.username,
    this.firstName,
    this.lastName,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.donations = 0,
    this.isLiked = false,
    this.isBookmarked = false,
  });

  // Getter for display name
  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (username != null) {
      return username!;
    }
    return 'Unknown User';
  }

  // Getter for post image (prioritize imageUrl over imagePath)
  String get postImage {
    return imageUrl ?? imagePath ?? '';
  }

  // Getter for profile image (placeholder for now)
  String get profileImage {
    return 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face';
  }

  factory SocialPost.fromJson(Map<String, dynamic> json) {
    log('=== Converting JSON to SocialPost ===');
    log('JSON data: $json');
    
    try {
      final post = SocialPost(
        id: json['id'] ?? 0,
        userId: json['user_id'] ?? 0,
        title: json['title'] ?? '',
        caption: json['caption'] ?? '',
        imagePath: json['image_path'],
        imageUrl: json['image_url'],
        hashtags: json['hashtags'] ?? '',
        createdAt: json['created_at'] ?? '',
        username: json['username'],
        firstName: json['first_name'],
        lastName: json['last_name'],
        likes: json['likes_count'] ?? 0,
        comments: json['comments_count'] ?? 0,
        shares: json['shares_count'] ?? 0,
        donations: json['donations_count'] ?? 0,
        timeAgo: _formatTimeAgo(json['created_at']),
        isLiked: json['is_liked'] ?? false,
        isBookmarked: json['is_bookmarked'] ?? false,
      );
      
      log('Successfully created SocialPost: ${post.title} by ${post.displayName}');
      return post;
    } catch (e) {
      log('Error creating SocialPost from JSON: $e');
      log('JSON that caused error: $json');
      rethrow;
    }
  }

  static String _formatTimeAgo(String? createdAt) {
    if (createdAt == null) return 'Unknown';
    
    try {
      final now = DateTime.now();
      final created = DateTime.parse(createdAt);
      final difference = now.difference(created);
      
      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${(difference.inDays / 7).floor()}w ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}

// Social Ad Model
class SocialAd {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String actionText;
  final String actionUrl;

  SocialAd({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.actionText,
    required this.actionUrl,
  });
}
