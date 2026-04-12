import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/post_model.dart';
import '../controllers/auth_controller.dart';
import '../controllers/post_controller.dart';
import '../controllers/like_controller.dart';
import '../controllers/comment_controller.dart';
import '../../../core/constants/app_colors.dart';
import 'comments_bottom_sheet.dart';

class PostCard extends StatelessWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header ──────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: post.userAvatarUrl != null 
                      ? NetworkImage(post.userAvatarUrl!) 
                      : null,
                  backgroundColor: AppColors.primary,
                  child: post.userAvatarUrl == null 
                      ? const Icon(Icons.person, color: Colors.white, size: 20) 
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    post.userName?.isNotEmpty == true ? post.userName! : 'Anonymous',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 8,
                  onSelected: (value) {
                    if (value == 'delete') {
                      _showDeleteDialog(context);
                    } else if (value == 'report') {
                      Get.snackbar('Report', 'Post reported for review');
                    }
                  },
                  itemBuilder: (context) {
                    final currentUser = Get.find<AuthController>().user.value;
                    final isOwner = currentUser?.id == post.userId;
                    
                    return [
                      if (isOwner)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, color: Colors.red, size: 20),
                              SizedBox(width: 12),
                              Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'report',
                        child: Row(
                          children: [
                            Icon(Icons.flag_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Report', style: TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),

          // ─── Media (Image / Video) ───────────────────────────────────────────
          if (post.mediaUrl != null && post.mediaType == 'photo')
            Container(
              color: Colors.black, // Dark background looks best for uncropped images
              width: double.infinity,
              height: 350,
              child: Image.network(
                post.mediaUrl!,
                fit: BoxFit.contain, // Guarantee 100% visibility of the physical image
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            )
          else if (post.mediaUrl != null && post.mediaType == 'video')
            VideoWidget(url: post.mediaUrl!),

          // ─── Action Buttons ──────────────────────────────────────────────────
          Row(
            children: [
              IconButton(
                onPressed: () {
                  final likeController = Get.find<LikeController>();
                  likeController.toggleLike(post);
                },
                icon: Icon(
                  post.isLikedByMe ? Icons.favorite : Icons.favorite_border,
                  color: post.isLikedByMe ? Colors.red : null,
                ),
              ),
              // Comment Button
              IconButton(
                onPressed: () => _openComments(context),
                icon: const Icon(Icons.chat_bubble_outline),
                tooltip: 'Comments',
              ),
              IconButton(
                onPressed: () {
                  String shareText = 'Check out this post on Suvarnams!\n\n';
                  if (post.content != null && post.content!.isNotEmpty) {
                    shareText += '"${post.content!}"\n\n';
                  }
                  if (post.mediaUrl != null) {
                    shareText += '${post.mediaUrl!}\n';
                  }
                  
                  Share.share(shareText.trim());
                }, 
                icon: const Icon(Icons.send_outlined),
                tooltip: 'Share',
              ),
            ],
          ),

          // ─── Caption & Details ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display likes
                Text(
                  '${post.likeCount} likes', 
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),

                // Caption
                if (post.content != null && post.content!.isNotEmpty)
                  RichText(
                    text: TextSpan(
                      style: DefaultTextStyle.of(context).style,
                      children: [
                        TextSpan(
                          text: '${post.userName?.isNotEmpty == true ? post.userName! : 'Anonymous'} ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: post.content!),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),

                // Comment count link
                if (post.commentCount > 0)
                  GestureDetector(
                    onTap: () => _openComments(context),
                    child: Text(
                      'View all ${post.commentCount} comment${post.commentCount == 1 ? '' : 's'}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ),
                const SizedBox(height: 6),

                // Timestamp
                Text(
                  _timeAgo(post.createdAt),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 0.5),
        ],
      ),
    );
  }

  // Simple relative time helper
  String _timeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  void _openComments(BuildContext context) {
    Get.find<CommentController>().loadComments(post.id);
    Get.bottomSheet(
      CommentsBottomSheet(postId: post.id),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // close dialog
              Get.find<PostController>().deletePost(post);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class VideoWidget extends StatefulWidget {
  final String url;
  const VideoWidget({super.key, required this.url});

  @override
  State<VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<VideoWidget> with AutomaticKeepAliveClientMixin {
  late VideoPlayerController _controller;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin
    return _controller.value.isInitialized
        ? GestureDetector(
            onTap: () {
              setState(() {
                _controller.value.isPlaying ? _controller.pause() : _controller.play();
              });
            },
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  VideoPlayer(_controller),
                  VideoProgressIndicator(_controller, allowScrubbing: true),
                  
                  // Only show the play button if the video is strictly paused
                  if (!_controller.value.isPlaying)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          )
        : Container(
            height: 350,
            color: Colors.black12,
            child: const Center(child: CircularProgressIndicator()),
          );
  }
}
