class PostModel {
  final String id;
  final String userId;
  final String? content;
  final String? mediaUrl;
  final String? mediaType;
  final DateTime createdAt;
  
  // Joined from public.users table
  final String? userName;
  final String? userAvatarUrl;
  
  // Likes system
  final int likeCount;
  final bool isLikedByMe;

  // Comments system
  final int commentCount;

  PostModel({
    required this.id,
    required this.userId,
    this.content,
    this.mediaUrl,
    this.mediaType,
    required this.createdAt,
    this.userName,
    this.userAvatarUrl,
    this.likeCount = 0,
    this.isLikedByMe = false,
    this.commentCount = 0,
  });

  factory PostModel.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    // Nested user data from the Supabase join: .select('*, users(name, avatar_url)')
    final userData = json['users'] as Map<String, dynamic>?;
    
    // Parse nested likes array from .select('..., likes(user_id)') to check if "I" liked it
    final likes = json['likes'] as List<dynamic>? ?? [];
    final isLiked = currentUserId != null && likes.any((like) => like['user_id'] == currentUserId);

    return PostModel(
      id: json['id'],
      userId: json['user_id'],
      content: json['content'],
      mediaUrl: json['media_url'],
      mediaType: json['media_type'],
      createdAt: DateTime.parse(json['created_at']),
      userName: userData?['name'],
      userAvatarUrl: userData?['avatar_url'],
      likeCount: json['like_count'] ?? 0,
      isLikedByMe: isLiked,
      commentCount: json['comment_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'content': content,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'like_count': likeCount,
    };
  }

  PostModel copyWith({
    int? likeCount,
    bool? isLikedByMe,
    int? commentCount,
  }) {
    return PostModel(
      id: id,
      userId: userId,
      content: content,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      createdAt: createdAt,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      likeCount: likeCount ?? this.likeCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      commentCount: commentCount ?? this.commentCount,
    );
  }
}

