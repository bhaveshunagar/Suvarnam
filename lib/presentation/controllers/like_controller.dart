import 'package:get/get.dart';
import '../../data/models/post_model.dart';
import '../../data/services/supabase_service.dart';
import 'post_controller.dart';

class LikeController extends GetxController {
  final SupabaseService _dbService = Get.find<SupabaseService>();
  final PostController _postController = Get.find<PostController>();

  Future<void> toggleLike(PostModel post) async {
    final currentUser = _dbService.currentUser;
    if (currentUser == null) return;
    final userId = currentUser.id;

    final isLiked = post.isLikedByMe;
    final currentIndex = _postController.posts.indexWhere((p) => p.id == post.id);
    if (currentIndex == -1) return;

    // 1. Optimistic UI Update (instant visual feedback)
    final updatedPost = post.copyWith(
      isLikedByMe: !isLiked,
      likeCount: isLiked ? (post.likeCount > 0 ? post.likeCount - 1 : 0) : post.likeCount + 1,
    );
    _postController.posts[currentIndex] = updatedPost;

    try {
      if (isLiked) {
        // Unlike: Remove from likes table
        await _dbService.client
            .from('likes')
            .delete()
            .match({'post_id': post.id, 'user_id': userId});

        // Decrement posts.like_count
        await _dbService.client.from('posts').update({
          'like_count': updatedPost.likeCount,
        }).eq('id', post.id);
      } else {
        // Like: Insert into likes table (unique constraint prevents dupes)
        await _dbService.client
            .from('likes')
            .insert({'post_id': post.id, 'user_id': userId});

        // Increment posts.like_count
        await _dbService.client.from('posts').update({
          'like_count': updatedPost.likeCount,
        }).eq('id', post.id);
      }
    } catch (e) {
      // Revert the optimistic update if network/database fails
      _postController.posts[currentIndex] = post;
      Get.snackbar('Error', 'Failed to update like: $e');
    }
  }
}
