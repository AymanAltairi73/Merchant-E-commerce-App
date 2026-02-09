import '../models/community_models.dart';

class CommunityService {
  // Singleton
  static final CommunityService _instance = CommunityService._internal();
  factory CommunityService() => _instance;
  CommunityService._internal();

  // Mock Data
  List<Post> _posts = [
    Post(
      id: '1',
      userName: 'Sara Ahmed',
      userImage: 'https://i.pravatar.cc/150?u=sara',
      postImage: 'https://picsum.photos/seed/fashion1/600/600',
      description: 'Loved this new summer collection! ☀️ #SummerVibes',
      likes: 124,
      isLiked: false,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      comments: [
        Comment(
          id: 'c1',
          userName: 'Noura',
          text: 'Looks amazing!',
          date: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      ],
    ),
    Post(
      id: '2',
      userName: 'Omar Ali',
      userImage: 'https://i.pravatar.cc/150?u=omar',
      postImage: 'https://picsum.photos/seed/tech1/600/400',
      description: 'Just got the new headphones. Sound quality is insane! 🎧',
      likes: 89,
      isLiked: true,
      date: DateTime.now().subtract(const Duration(days: 1)),
      comments: [],
    ),
    Post(
      id: '3',
      userName: 'Laila Mahmoud',
      userImage: 'https://i.pravatar.cc/150?u=laila',
      postImage: 'https://picsum.photos/seed/decor1/600/500',
      description: 'My living room setup is finally complete.',
      likes: 256,
      isLiked: false,
      date: DateTime.now().subtract(const Duration(days: 2)),
      comments: [],
    ),
  ];

  List<Post> get posts => _posts;

  void toggleLike(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = post.copyWith(
        likes: post.isLiked ? post.likes - 1 : post.likes + 1,
        isLiked: !post.isLiked,
      );
    }
  }

  void addComment(String postId, String text) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      final newComment = Comment(
        id: DateTime.now().toIso8601String(),
        userName: 'Me', // Dynamic user in real app
        text: text,
        date: DateTime.now(),
      );
      _posts[index] = post.copyWith(comments: [...post.comments, newComment]);
    }
  }
}
