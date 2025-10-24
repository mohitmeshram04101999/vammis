import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'model/reel_model.dart';

class ReelsController extends GetxController {
  RxList<ReelModel> reels = <ReelModel>[].obs;
  RxInt currentReelIndex = 0.obs;
  RxBool isLoading = false.obs;
  RxBool isPlaying = true.obs;

  // Video controllers for each reel
  final Map<int, Player> videoControllers = {};
  final Map<int, VideoController> videoPlayerControllers = {};

  @override
  void onInit() {
    super.onInit();
    loadDummyReels();
  }

  @override
  void onClose() {
    // Dispose all video controllers
    for (var player in videoControllers.values) {
      player.dispose();
    }
    // VideoController doesn't have dispose method, it's managed by Player
    videoPlayerControllers.clear();
    super.onClose();
  }

  void loadDummyReels() {
    isLoading(true);

    // Dummy data for reels
    reels.value = [
      ReelModel(
        id: '1',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        thumbnailUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg',
        title: 'Amazing Nature Video',
        description: 'Beautiful nature scenes with amazing wildlife',
        likes: 1250,
        comments: 89,
        shares: 45,
        user: ReelUser(
          id: '1',
          username: 'nature_lover',
          profileImage:
              'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
        ),
        isLiked: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ReelModel(
        id: '2',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
        thumbnailUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ElephantsDream.jpg',
        title: 'Elephant Dream Adventure',
        description: 'Follow the journey of two elephants in a dream world',
        likes: 2100,
        comments: 156,
        shares: 78,
        user: ReelUser(
          id: '2',
          username: 'dream_adventures',
          profileImage:
              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
        ),
        isLiked: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      ReelModel(
        id: '3',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
        thumbnailUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerBlazes.jpg',
        title: 'Fire and Flames',
        description: 'Intense action with fire and explosions',
        likes: 3200,
        comments: 234,
        shares: 123,
        user: ReelUser(
          id: '3',
          username: 'action_films',
          profileImage:
              'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face',
        ),
        isLiked: false,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ReelModel(
        id: '4',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
        thumbnailUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerEscapes.jpg',
        title: 'Escape Adventure',
        description: 'Thrilling escape sequences and action',
        likes: 1800,
        comments: 98,
        shares: 67,
        user: ReelUser(
          id: '4',
          username: 'thriller_movies',
          profileImage:
              'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
        ),
        isLiked: false,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ReelModel(
        id: '5',
        videoUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
        thumbnailUrl:
            'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerFun.jpg',
        title: 'Fun and Games',
        description: 'Light-hearted fun and entertainment',
        likes: 950,
        comments: 45,
        shares: 23,
        user: ReelUser(
          id: '5',
          username: 'fun_creator',
          profileImage:
              'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&h=150&fit=crop&crop=face',
        ),
        isLiked: true,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];

    isLoading(false);
  }

  void onReelChanged(int index) {
    currentReelIndex(index);

    // Pause all other videos
    for (int i = 0; i < reels.length; i++) {
      if (i != index && videoControllers.containsKey(i)) {
        videoControllers[i]?.pause();
      }
    }

    // Play current video
    if (videoControllers.containsKey(index)) {
      videoControllers[index]?.play();
    } else {
      // Initialize video if not already done
      initializeVideo(index);
    }
  }

  void togglePlayPause() {
    if (videoControllers.containsKey(currentReelIndex.value)) {
      if (isPlaying.value) {
        videoControllers[currentReelIndex.value]?.pause();
        isPlaying(false);
      } else {
        videoControllers[currentReelIndex.value]?.play();
        isPlaying(true);
      }
    }
  }

  void likeReel(int index) {
    if (index < reels.length) {
      final reel = reels[index];
      if (reel.isLiked) {
        reels[index] = reel.copyWith(isLiked: false, likes: reel.likes - 1);
      } else {
        reels[index] = reel.copyWith(isLiked: true, likes: reel.likes + 1);
      }
      reels.refresh();
    }
  }

  void shareReel(int index) {
    if (index < reels.length) {
      final reel = reels[index];
      reels[index] = reel.copyWith(shares: reel.shares + 1);
      reels.refresh();
    }
  }

  Player? getVideoController(int index) {
    if (!videoControllers.containsKey(index)) {
      final player = Player();
      videoControllers[index] = player;
    }
    return videoControllers[index];
  }

  VideoController? getVideoPlayerController(int index) {
    if (!videoPlayerControllers.containsKey(index)) {
      final videoController = VideoController(videoControllers[index]!);
      videoPlayerControllers[index] = videoController;
    }
    return videoPlayerControllers[index];
  }

  void initializeVideo(int index) {
    if (index < reels.length) {
      try {
        final reel = reels[index];
        final player = getVideoController(index);

        if (player != null) {
          player.open(Media(reel.videoUrl));
          player.play();
        }
      } catch (e) {
        print('Error initializing video for index $index: $e');
      }
    }
  }

  void disposeVideo(int index) {
    if (videoControllers.containsKey(index)) {
      videoControllers[index]?.dispose();
      videoControllers.remove(index);
    }
    if (videoPlayerControllers.containsKey(index)) {
      // VideoController doesn't have dispose method, it's managed by Player
      videoPlayerControllers.remove(index);
    }
  }

  // Instagram-like features
  void followUser(int index) {
    if (index < reels.length) {
      // In a real app, this would make an API call
      print('Following user: ${reels[index].user.username}');
    }
  }

  void reportReel(int index) {
    if (index < reels.length) {
      // In a real app, this would show a report dialog
      print('Reporting reel: ${reels[index].id}');
    }
  }

  void blockUser(int index) {
    if (index < reels.length) {
      // In a real app, this would block the user
      print('Blocking user: ${reels[index].user.username}');
    }
  }

  void copyLink(int index) {
    if (index < reels.length) {
      // In a real app, this would copy the reel link to clipboard
      print('Copying link for reel: ${reels[index].id}');
    }
  }

  void openComments(int index) {
    if (index < reels.length) {
      // This will be handled by the widget to show the bottom sheet
      print('Opening comments for reel: ${reels[index].id}');
    }
  }

  void openUserProfile(int index) {
    if (index < reels.length) {
      // In a real app, this would open user profile
      print('Opening profile for user: ${reels[index].user.username}');
    }
  }
}
