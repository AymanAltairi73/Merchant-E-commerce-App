class Comment {
  final String id;
  final String userName;
  final String text;
  final DateTime date;

  Comment({
    required this.id,
    required this.userName,
    required this.text,
    required this.date,
  });
}

class Post {
  final String id;
  final String userName;
  final String userImage;
  final String postImage;
  final String description;
  final int likes;
  final bool isLiked;
  final DateTime date;
  final List<Comment> comments;

  Post({
    required this.id,
    required this.userName,
    required this.userImage,
    required this.postImage,
    required this.description,
    required this.likes,
    this.isLiked = false,
    required this.date,
    this.comments = const [],
  });

  Post copyWith({int? likes, bool? isLiked, List<Comment>? comments}) {
    return Post(
      id: id,
      userName: userName,
      userImage: userImage,
      postImage: postImage,
      description: description,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      date: date,
      comments: comments ?? this.comments,
    );
  }
}
