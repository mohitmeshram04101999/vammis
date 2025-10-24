import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:media_kit/media_kit.dart';

import '../model/reel_model.dart';
import '../reels_controller.dart';
import 'reel_comment_bottom_sheet.dart';

class ReelItemWidget extends StatefulWidget {
  final ReelModel reel;
  final int index;
  final ReelsController controller;

  const ReelItemWidget({
    super.key,
    required this.reel,
    required this.index,
    required this.controller,
  });

  @override
  State<ReelItemWidget> createState() => _ReelItemWidgetState();
}

class _ReelItemWidgetState extends State<ReelItemWidget>
    with TickerProviderStateMixin {
  VideoController? videoController;
  bool isInitialized = false;
  bool hasError = false;
  late AnimationController _likeAnimationController;
  late AnimationController _heartAnimationController;
  late Animation<double> _heartScaleAnimation;
  bool _showHeartAnimation = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _likeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _heartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _heartScaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _heartAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  void _initializeVideo() {
    if (!isInitialized && !hasError) {
      try {
        final player = widget.controller.getVideoController(widget.index);
        if (player != null) {
          videoController = VideoController(player);
          player.open(Media(widget.reel.videoUrl));
          player.play();
          setState(() {
            isInitialized = true;
          });
        }
      } catch (e) {
        print('Error initializing video: $e');
        setState(() {
          hasError = true;
          isInitialized = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _likeAnimationController.dispose();
    _heartAnimationController.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    if (!widget.reel.isLiked) {
      widget.controller.likeReel(widget.index);
    }

    setState(() {
      _showHeartAnimation = true;
    });

    _heartAnimationController.forward().then((_) {
      setState(() {
        _showHeartAnimation = false;
      });
      _heartAnimationController.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Stack(
        children: [
          // Video Player
          if (isInitialized && videoController != null)
            Video(
              controller: videoController!,
              controls: NoVideoControls,
              fit: BoxFit.cover,
            )
          else
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child: CachedNetworkImage(
                imageUrl: widget.reel.thumbnailUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.black,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.black,
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_outline,
                      color: Colors.white,
                      size: 80,
                    ),
                  ),
                ),
              ),
            ),

          // Double tap to like gesture
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                widget.controller.togglePlayPause();
              },
              onDoubleTap: _onDoubleTap,
              child: Container(
                color: Colors.transparent,
                child: Obx(() {
                  if (!widget.controller.isPlaying.value) {
                    return const Center(
                      child: Icon(
                        Icons.play_circle_fill,
                        color: Colors.white,
                        size: 80,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ),
            ),
          ),

          // Heart animation on double tap
          if (_showHeartAnimation)
            Center(
              child: AnimatedBuilder(
                animation: _heartScaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _heartScaleAnimation.value,
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 100,
                    ),
                  );
                },
              ),
            ),

          // Right side action buttons (Instagram style)
          Positioned(
            right: 12,
            bottom: 100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Profile Image with follow button
                _buildProfileSection(),
                const SizedBox(height: 24),

                // Like Button
                _buildActionButton(
                  icon: widget.reel.isLiked
                      ? Icons.favorite
                      : Icons.favorite_border,
                  count: widget.reel.likes,
                  color: widget.reel.isLiked ? Colors.red : Colors.white,
                  onTap: () {
                    widget.controller.likeReel(widget.index);
                    _likeAnimationController.forward().then((_) {
                      _likeAnimationController.reverse();
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Comment Button
                _buildActionButton(
                  icon: Icons.chat_bubble_outline,
                  count: widget.reel.comments,
                  onTap: () {
                    _showCommentBottomSheet();
                  },
                ),
                const SizedBox(height: 24),

                // Share Button
                _buildActionButton(
                  icon: Icons.send,
                  count: widget.reel.shares,
                  onTap: () {
                    widget.controller.shareReel(widget.index);
                  },
                ),
                const SizedBox(height: 24),

                // More Options
                GestureDetector(
                  onTap: () {
                    _showMoreOptions();
                  },
                  child: const Icon(
                    Icons.more_vert,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),

          // Bottom content (Instagram style)
          Positioned(
            left: 12,
            right: 80,
            bottom: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Username with follow button
                Row(
                  children: [
                    Text(
                      '@${widget.reel.user.username}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        widget.controller.followUser(widget.index);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Follow',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Description with hashtags
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: widget.reel.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                      const TextSpan(
                        text: ' #fyp #viral #trending',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Music info with dancing icon
                Row(
                  children: [
                    const Icon(
                      Icons.music_note,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Original Sound - ${widget.reel.user.username}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.graphic_eq,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),


        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            widget.controller.openUserProfile(widget.index);
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: widget.reel.user.profileImage,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[800],
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[800],
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 15 ),
        GestureDetector(
          onTap: () {
            widget.controller.followUser(widget.index);
          },
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required int count,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _likeAnimationController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_likeAnimationController.value * 0.2),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            _formatNumber(count),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _buildOptionItem(Icons.report, 'Report', () {
              widget.controller.reportReel(widget.index);
            }),
            _buildOptionItem(Icons.block, 'Block', () {
              widget.controller.blockUser(widget.index);
            }),
            _buildOptionItem(Icons.copy, 'Copy Link', () {
              widget.controller.copyLink(widget.index);
            }),
            _buildOptionItem(Icons.share, 'Share to...', () {
              widget.controller.shareReel(widget.index);
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        text,
        style: const TextStyle(color: Colors.white),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _showCommentBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ReelCommentBottomSheet(
        reel: widget.reel,
        reelIndex: widget.index,
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return number.toString();
    }
  }
}
