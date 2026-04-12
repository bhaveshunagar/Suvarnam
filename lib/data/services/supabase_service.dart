import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/comment_model.dart';
import '../models/post_model.dart';
import '../models/suvarnam_info_model.dart';
import '../models/center_model.dart';

class SupabaseService {
  final SupabaseClient client = Supabase.instance.client;

  // --- Auth Methods ---
  
  Future<AuthResponse> signUp(String email, String password,
      {String? name}) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: name != null ? {'display_name': name} : null,
    );

    // Insert user data into 'users' table if signup succeeded
    // Note: If you used the SQL Trigger from Step 1, this step is technically redundant but 
    // satisfies the requirement of handling it from the Flutter application layer.
    if (response.user != null) {
      await client.from('users').upsert({
        'id': response.user!.id,
        'email': email,
        'name': name ?? '',
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    return response;
  }

  Future<AuthResponse> login(String email, String password) async {
    return await client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> logout() async {
    await client.auth.signOut();
  }

  User? get currentUser => client.auth.currentUser;

  // --- Database Methods ---

  Future<List<PostModel>> fetchPosts({int offset = 0, int limit = 10}) async {
    final response = await client
        .from('posts')
        .select('*, users(name, avatar_url), likes(user_id)')
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
    
    final currentUserId = client.auth.currentUser?.id;
    return (response as List)
        .map((json) => PostModel.fromJson(json, currentUserId: currentUserId))
        .toList();
  }

  Future<void> createPost(PostModel post) async {
    await client.from('posts').insert(post.toJson());
  }

  Future<void> deletePost(String postId, String? mediaUrl) async {
    // 1. Delete DB Record (Supabase Handles Likes CASCADE automatically)
    await client.from('posts').delete().eq('id', postId);
    
    // 2. Delete media from storage if it exists to strictly limit storage bloat
    if (mediaUrl != null && mediaUrl.isNotEmpty) {
      try {
        // Extract the exact internal path from the full public URL string
        final splitToken = '${AppConstants.postsBucket}/';
        if (mediaUrl.contains(splitToken)) {
          final path = mediaUrl.split(splitToken).last;
          await client.storage.from(AppConstants.postsBucket).remove([path]);
        }
      } catch (e) {
        // We catch strictly here so DB success still resolves positively
        print('Warning: Failed to gracefully delete media $e');
      }
    }
  }

  // --- Comment Methods ---

  Future<List<CommentModel>> fetchComments(String postId) async {
    final response = await client
        .from('comments')
        .select('*, users(name, avatar_url)')
        .eq('post_id', postId)
        .order('created_at', ascending: true);
    return (response as List).map((json) => CommentModel.fromJson(json)).toList();
  }

  Future<CommentModel> addComment(String postId, String content) async {
    final userId = client.auth.currentUser!.id;

    // 1. Insert comment
    final response = await client
        .from('comments')
        .insert({'post_id': postId, 'user_id': userId, 'content': content})
        .select('*, users(name, avatar_url)')
        .single();

    // 2. Increment comment_count on the post
    await client.rpc('increment_comment_count', params: {'p_post_id': postId});

    return CommentModel.fromJson(response);
  }

  Future<void> deleteComment(String commentId, String postId) async {
    await client.from('comments').delete().eq('id', commentId);
    await client.rpc('decrement_comment_count', params: {'p_post_id': postId});
  }

  // --- Centers Methods ---

  Future<List<CenterModel>> fetchCenters() async {
    final response = await client
        .from('centers')
        .select()
        .order('name', ascending: true);
    return (response as List).map((json) => CenterModel.fromJson(json)).toList();
  }

  // --- Suvarnam Info Methods ---

  Future<List<SuvarnamInfoModel>> fetchSuvarnamInfo() async {
    final response = await client
        .from('suvarnam_info')
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((json) => SuvarnamInfoModel.fromJson(json)).toList();
  }

  Future<SuvarnamInfoModel> addSuvarnamInfo(SuvarnamInfoModel info) async {
    final response = await client
        .from('suvarnam_info')
        .insert(info.toJson())
        .select()
        .single();
    return SuvarnamInfoModel.fromJson(response);
  }

  Future<SuvarnamInfoModel> updateSuvarnamInfo(SuvarnamInfoModel info) async {
    final response = await client
        .from('suvarnam_info')
        .update(info.toJson())
        .eq('id', info.id)
        .select()
        .single();
    return SuvarnamInfoModel.fromJson(response);
  }

  Future<void> deleteSuvarnamInfo(String id) async {
    await client.from('suvarnam_info').delete().eq('id', id);
  }

  // --- Storage Methods ---

  Future<String> uploadMedia(File file, String path) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    final fullPath = '$path/$fileName';
    
    await client.storage.from(AppConstants.postsBucket).upload(fullPath, file);
    
    final String publicUrl = client.storage.from(AppConstants.postsBucket).getPublicUrl(fullPath);
    return publicUrl;
  }
}
