import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/post_controller.dart';
import '../../widgets/post_card.dart';
import '../../widgets/post_shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PostController _postController = Get.find<PostController>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Prevent triggering if we are already loading or searching
    if (_postController.isFetchingMore.value || _postController.isLoading.value) return;

    // Trigger fetch if within 300 pixels of the bottom
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      _postController.fetchMorePosts();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suvarnams', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _postController.fetchPosts,
          ),
        ],
      ),
      body: Obx(() {
        if (_postController.isLoading.value) {
          return ListView.builder(
            itemCount: 3,
            itemBuilder: (context, index) => const PostShimmer(),
          );
        }

        if (_postController.posts.isEmpty) {
          return const Center(child: Text('No posts yet'));
        }

        return RefreshIndicator(
          onRefresh: _postController.fetchPosts,
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _postController.posts.length + 1, // +1 for the loading spinner or end text
            itemBuilder: (context, index) {
              if (index < _postController.posts.length) {
                return PostCard(post: _postController.posts[index]);
              } else {
                // Determine what to show at the absolute bottom
                if (_postController.isFetchingMore.value) {
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else {
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: Text(
                        "You've caught up!",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }
              }
            },
          ),
        );
      }),
    );
  }
}
