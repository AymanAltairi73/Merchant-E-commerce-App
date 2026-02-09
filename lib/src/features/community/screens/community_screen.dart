import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/community_models.dart';
import '../services/community_service.dart';
import '../widgets/post_card.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final CommunityService _service = CommunityService();

  void _handleLike(String postId) {
    setState(() {
      _service.toggleLike(postId);
    });
  }

  void _showImageZoom(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: InteractiveViewer(child: CachedNetworkImage(imageUrl: imageUrl)),
      ),
    );
  }

  void _showComments(Post post) {
    final commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          height: 400,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Comments', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Expanded(
                child: post.comments.isEmpty
                    ? const Center(child: Text('No comments yet.'))
                    : ListView.builder(
                        itemCount: post.comments.length,
                        itemBuilder: (context, index) {
                          final c = post.comments[index];
                          return ListTile(
                            title: Text(
                              c.userName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(c.text),
                            trailing: Text(
                              '${c.date.hour}:${c.date.minute}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      decoration: const InputDecoration(
                        hintText: 'Add a comment...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.blue),
                    onPressed: () {
                      if (commentController.text.isNotEmpty) {
                        setState(() {
                          _service.addComment(post.id, commentController.text);
                        });
                        Navigator.pop(
                          context,
                        ); // Close for simplicity, or rebuild sheet
                        _showComments(
                          post,
                        ); // Reopen to show new comment (quick hack)
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _service.posts.length,
        itemBuilder: (context, index) {
          final post = _service.posts[index];
          return PostCard(
            post: post,
            onLike: () => _handleLike(post.id),
            onComment: () => _showComments(post),
            onImageTap: () => _showImageZoom(post.postImage),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Future: Implement Add Post
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Create Post Coming Soon!')),
          );
        },
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
