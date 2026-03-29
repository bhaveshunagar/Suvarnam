import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../controllers/nav_controller.dart';
import '../../controllers/post_controller.dart';
import '../../../core/constants/app_colors.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final PostController _postController = Get.find<PostController>();
  final NavigationController _navController = Get.find<NavigationController>();
  final TextEditingController _contentController = TextEditingController();
  
  File? _selectedMedia;
  String? _mediaType; // 'photo' or 'video'

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedMedia = File(image.path);
        _mediaType = 'photo';
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedMedia = File(video.path);
        _mediaType = 'video';
      });
    }
  }

  void _clearMedia() {
    setState(() {
      _selectedMedia = null;
      _mediaType = null;
    });
  }

  void _submitPost() async {
    final content = _contentController.text.trim();
    if (content.isEmpty && _selectedMedia == null) {
      Get.snackbar('Error', 'Post cannot be completely empty');
      return;
    }

    await _postController.createPost(
      content,
      media: _selectedMedia,
      mediaType: _mediaType,
    );
    
    // Clear form
    _contentController.clear();
    _clearMedia();
    
    // Auto redirect to Home Tab
    _navController.changeTab(0);
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post'),
        actions: [
          Obx(() => _postController.isUploading.value
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : TextButton(
                  onPressed: _submitPost,
                  child: const Text('POST', style: TextStyle(fontWeight: FontWeight.bold)),
                )),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Text Input ──────────────────────────────────────────────────
              TextField(
                controller: _contentController,
                autofocus: true,
                maxLines: 6,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: "What's on your mind?",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.inputFillDark 
                      : AppColors.inputFillLight,
                ),
              ),
              const SizedBox(height: 16),

              // ─── Media Preview ───────────────────────────────────────────────
              if (_selectedMedia != null)
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                        color: Colors.black12,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _mediaType == 'photo'
                          ? Container(
                              color: Colors.black,
                              child: Image.file(_selectedMedia!, fit: BoxFit.contain),
                            )
                          : LocalVideoPreview(file: _selectedMedia!),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: _clearMedia,
                        child: CircleAvatar(
                          backgroundColor: Colors.black.withValues(alpha: 0.6),
                          child: const Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              
              const SizedBox(height: 24),
              
              // ─── Media Buttons ───────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text('Add Photo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickVideo,
                      icon: const Icon(Icons.videocam),
                      label: const Text('Add Video'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LocalVideoPreview extends StatefulWidget {
  final File file;
  const LocalVideoPreview({super.key, required this.file});

  @override
  State<LocalVideoPreview> createState() => _LocalVideoPreviewState();
}

class _LocalVideoPreviewState extends State<LocalVideoPreview> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        setState(() {}); // Redraw after initializing to show first frame
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.value.isInitialized
        ? GestureDetector(
            onTap: () {
              setState(() {
                _controller.value.isPlaying ? _controller.pause() : _controller.play();
              });
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Constrain video to its original aspect ratio smoothly within the 250px container
                AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
                if (!_controller.value.isPlaying)
                  Container(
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
              ],
            ),
          )
        : const Center(child: CircularProgressIndicator());
  }
}

