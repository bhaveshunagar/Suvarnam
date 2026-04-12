import 'package:get/get.dart';
import '../../data/models/comment_model.dart';
import '../../data/services/supabase_service.dart';
import '../../data/models/post_model.dart';
import 'post_controller.dart';

class CommentController extends GetxController {
  final SupabaseService _db = Get.find<SupabaseService>();

  final RxList<CommentModel> comments = <CommentModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isPosting = false.obs;

  String? _currentPostId;

  /// Load comments for a given post. Call this when the bottom sheet opens.
  Future<void> loadComments(String postId) async {
    _currentPostId = postId;
    comments.clear();
    isLoading.value = true;
    try {
      final fetched = await _db.fetchComments(postId);
      comments.assignAll(fetched);
    } catch (e) {
      Get.snackbar('Error', 'Could not load comments: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Post a new comment with Optimistic UI.
  Future<void> postComment(String postId, String content) async {
    if (content.trim().isEmpty) return;
    
    isPosting.value = true;

    // Optimistic placeholder
    final authUser = _db.currentUser;
    final optimistic = CommentModel(
      id: 'optimistic_${DateTime.now().millisecondsSinceEpoch}',
      postId: postId,
      userId: authUser?.id ?? '',
      content: content.trim(),
      createdAt: DateTime.now(),
      userName: authUser?.userMetadata?['display_name'] ?? 'You',
      userAvatarUrl: null,
    );

    comments.add(optimistic);
    _updateFeedCount(postId, 1);

    try {
      final real = await _db.addComment(postId, content.trim());
      // Replace optimistic entry with the real server data (with avatar, etc)
      final idx = comments.indexWhere((c) => c.id == optimistic.id);
      if (idx != -1) comments[idx] = real;
    } catch (e) {
      // Revert on failure
      comments.remove(optimistic);
      _updateFeedCount(postId, -1);
      Get.snackbar('Error', 'Failed to post comment: $e');
    } finally {
      isPosting.value = false;
    }
  }

  /// Delete a comment the user owns.
  Future<void> deleteComment(CommentModel comment) async {
    final idx = comments.indexOf(comment);
    if (idx == -1) return;

    // Optimistic removal
    comments.removeAt(idx);
    _updateFeedCount(comment.postId, -1);

    try {
      await _db.deleteComment(comment.id, comment.postId);
    } catch (e) {
      // Revert
      comments.insert(idx, comment);
      _updateFeedCount(comment.postId, 1);
      Get.snackbar('Error', 'Could not delete comment: $e');
    }
  }

  /// Updates the comment count on the matching post in the feed reactively.
  void _updateFeedCount(String postId, int delta) {
    try {
      final postController = Get.find<PostController>();
      final posts = postController.posts;
      final idx = posts.indexWhere((p) => p.id == postId);
      if (idx != -1) {
        final updated = posts[idx].copyWith(
          commentCount: (posts[idx].commentCount + delta).clamp(0, 999999),
        );
        postController.posts[idx] = updated;
      }
    } catch (_) {}
  }

  String get currentPostId => _currentPostId ?? '';
}
