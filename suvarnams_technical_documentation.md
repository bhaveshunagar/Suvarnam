# Suvarnams Social App - Technical Documentation

## Project Overview

**Suvarnams** is a modern, high-performance social media application built with Flutter. It follows an Instagram-inspired design philosophy, prioritizing clean aesthetics, rich media interaction, and a seamless user experience. The app uses **Supabase** as its backend for authentication, database (PostgreSQL), and media storage.

---

## App Architecture & Logic Flow

### 1. Technology Stack

- **Framework**: Flutter (Dart)
- **State Management**: GetX (Reactive approach)
- **Backend-as-a-Service**: Supabase
- **State Persistence**: GetX Services + Supabase Auth Session

### 2. Directory Structure

```text
lib/
├── bindings/       # Dependency injection (GetX Bindings)
├── core/           # Constants, App Colors, Central Theme, Utility Validators
├── data/
│   ├── models/     # PostModel, UserModel
│   └── services/   # SupabaseService (API & Storage interactions)
└── presentation/
    ├── controllers/ # Logic & State (Auth, Post, Like, Navigation)
    ├── screens/     # UI Screens (Auth, Home, Create, Profile, Splash)
    └── widgets/     # Reusable components (PostCard, Shimmer, VideoPlayer)
```

### 3. Core Logic Flows

- **Authentication**: Managed by `AuthController`. Uses `onAuthStateChange` to reactively redirect users between the Auth screens and the Main app based on their login status.
- **Home Feed**: Uses a `ListView.builder` with a scroll listener for **Pagination**. It fetches data in batches of 10 from the `posts` table using Supabase `.range()`.
- **Media Handling**: Supports Photo and Video. Media is uploaded to the `post-media` bucket in Supabase Storage. Private internal paths are mapped to public URLs for client consumption.
- **Optimistic UI (Likes)**: When a user taps 'Like', the `LikeController` updates the local GetX list instantly for a zero-latency feel, while performing the database update in the background. If the update fails, the UI state is rolled back.

---

## Features & Functionality

| Feature                | Description                                                                                                          |
| :--------------------- | :------------------------------------------------------------------------------------------------------------------- |
| **Auth System**        | Robust Email/Password login, Signup, and Auto-redirection.                                                           |
| **Instagram Feed**     | Edge-to-edge media cards with full-width images/videos.                                                              |
| **Rich Post Creation** | Multi-media support (Photo/Video up to 20s) with live local previews.                                                |
| **Shimmer Loading**    | Professional skeleton placeholders for zero-flicker loading states.                                                  |
| **Infinite Scroll**    | Lazy-loading pagination for high efficiency.                                                                         |
| **Like & Share**       | Reactive likes and native OS-level sharing functionality.                                                            |
| **Post Management**    | Owners can delete posts; the app automatically cleans up both the Database record and the raw Media file in Storage. |

---

## Key Technical Decisions & Tools

- **GetX (State Management)**: Chosen for its simplicity and the ability to separate logic from UI effectively using a reactive `controller` pattern.
- **Supabase PostgreSQL Joins**: Used `.select('*, users(name, avatar_url), likes(user_id)')` to pull author profiles and "isLikedByMe" status in a single database round-trip.
- **AutomaticKeepAliveClientMixin**: Implemented in post videos to prevent the video player from disposing and re-initializing whenever a user scrolls slightly away from it.
- **Custom Shimmer UI**: Built to solve "jumpy" layouts; the app reserves exactly 350px for media slots before the image/video has finished downloading.
- **`share_plus` Integration**: Utilizes the native system share sheet for sharing post content and media links externally.

---

## Step-by-Step Implementation Details

### Phase 1: Authentication & Layout

1.  Initialized Supabase and configured basic `AuthController`.
2.  Built custom Auth UI components (Login/Signup) with form validation.
3.  Resolved "SocketException" in release mode by adding `INTERNET` permissions to the Android Manifest.

### Phase 2: Post Engine & Media

1.  Setup `PostModel` with support for joined user data.
2.  Integrated `image_picker` for gallery access and `video_player` for playback.
3.  Implemented the `PostCard` UI with full-width `BoxFit.contain` rendering to prevent accidental cropping of user photos.

### Phase 3: Interaction & Performance

1.  Developed the `LikeController` with optimistic UI updates.
2.  Built the `ShimmerLoading` system to replace generic progress indicators.
3.  Implemented batch-based pagination in the `PostController` using scroll offset tracking.
4.  Created a recursive deletion logic that wipes database rows (likes/posts) and physical storage files simultaneously.

---

## Important Code Snippets

### Optimistic UI Update (Likes)

```dart
Future<void> toggleLike(PostModel post) async {
  // 1. Update UI Instantly
  final updatedPost = post.copyWith(isLikedByMe: !post.isLikedByMe, ...);
  posts[index] = updatedPost;

  try {
    // 2. Commit to Database
    await db.updateLikeInSupabase(post.id);
  } catch (e) {
    // 3. Revert if failed
    posts[index] = post;
  }
}
```

### Batch Pagination Query

```dart
final response = await client
    .from('posts')
    .select('*, users(name, avatar_url), likes(user_id)')
    .order('created_at', ascending: false)
    .range(offset, offset + limit - 1);
```

---

## Technical Notes for Developers

- **Media Limits**: Video is currently capped at **20 seconds** via the `Validators` class.
- **Layout Locking**: The `PostCard` enforces a `350px` height for media to ensure a stable scrolling experience.
- **Redirection**: `onAuthStateChange` is the source of truth for navigation; do not manually navigate between Auth and Home screens unless necessary.

## Future Possible Improvements

- [ ] Implement a Commenting system (nested table joins already supported).
- [ ] Add Direct Messaging (DM) functionality using Supabase Realtime levels.
- [ ] Implement In-app Image Editing/Cropping in the Create Post flow.
- [ ] Add User Search and Discover tabs.

Implementation Plan - Social Comments System (Refined)
This plan outlines the technical implementation of a high-performance, Instagram-style comment system for the Suvarnams app.

User Review Required
IMPORTANT

Database Migration Needed: Before starting the code changes, you must execute the following SQL in your Supabase SQL Editor. This adds the comments table and updates the posts table to track comment counts.

Step 1: Execute SQL in Supabase Dashboard
sql
-- 1. Create Comments Table
CREATE TABLE public.comments (
id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
post_id UUID REFERENCES public.posts(id) ON DELETE CASCADE NOT NULL,
user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
content TEXT NOT NULL,
created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);
-- 2. Performance: Add Index for post_id for faster list fetching
CREATE INDEX idx_comments_post_id ON public.comments(post_id);
-- 3. Update Posts Table to track counts
ALTER TABLE public.posts ADD COLUMN IF NOT EXISTS comment_count INTEGER DEFAULT 0;
-- 4. Enable RLS
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;
-- 5. Policies
CREATE POLICY "Everyone can view comments" ON public.comments FOR SELECT USING (true);
CREATE POLICY "Authenticated users can post comments" ON public.comments FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can delete their own comments" ON public.comments FOR DELETE USING (auth.uid() = user_id);
Proposed Changes

1. Data Layer (Models & Services)
   [NEW]
   comment_model.dart
   Define CommentModel with id, postId, userId, content, createdAt.
   Include factory for nested joins from users table (userName, userAvatarUrl).
   [MODIFY]
   post_model.dart
   Include commentCount in the main data object.
   Update fromJson to parse the new column from Supabase.
   [MODIFY]
   supabase_service.dart
   fetchComments(String postId): Fetches comments joining user details, ordered by created_at.
   addComment(String postId, String content): Inserts comment and increments the comment_count on the post record.
   deleteComment(String commentId, String postId): Removes comment and decrements count.
2. Presentation Layer (GetX Controllers)
   [NEW]
   comment_controller.dart
   State: obs list of comments, isLoading.
   Optimistic UI: Implement postComment so it adds to the local list before the server confirmation, providing that "instant" feel.
   Cleanup: Integrate with PostController to update the count visually on the home feed immediately.
3. UI Layer (Instagram-Style Flow)
   [NEW]
   comments_bottom_sheet.dart
   Draggable bottom sheet (Get.bottomSheet).
   Header with "Comments" title.
   Scrollable list of comments with user avatars and "Time ago" stamps.
   Sticky Input: A fixed text field at the bottom with a "Post" button that persists even while scrolling.
   [MODIFY]
   post_card.dart
   Re-add the chat_bubble_outline icon.
   Show the post.commentCount as a clickable text (e.g., "View all 5 comments") below the caption.
   Verification Plan
   Manual Verification
   Posting: Verify comment appears instantly and correctly syncs to Supabase.
   Deletion: Verify users can only delete their own comments via long-press or a swipe-to-delete gesture.
   Feed Sync: Verify that adding a comment in the Bottom Sheet correctly updates the count on the Home Screen card in real-time.
   Auth Check: Ensure unauthenticated users (if any) are prompted before they can type.
