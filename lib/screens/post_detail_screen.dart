import 'package:flutter/material.dart';
import '../models/post.dart';
import '../models/comment.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/comment_tile.dart';
import '../widgets/user_card.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;
  final int userId;

  const PostDetailScreen({
    super.key,
    required this.postId,
    required this.userId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final ApiService _api = ApiService();

  late Future<Post> _post;
  late Future<List<Comment>> _comments;
  late Future<User> _user;

  @override
  void initState() {
    super.initState();
    _post = _api.getPost(widget.postId);
    _comments = _api.getComments(widget.postId);
    _user = _api.getUser(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Publicación',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE0E0E0), height: 1),
        ),
      ),
      body: FutureBuilder<Post>(
        future: _post,
        builder: (context, postSnap) {
          if (postSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (postSnap.hasError) {
            return const Center(child: Text('Error al cargar el post'));
          }

          final post = postSnap.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildPostCard(post),
              const SizedBox(height: 16),
              FutureBuilder<User>(
                future: _user,
                builder: (context, userSnap) {
                  if (userSnap.connectionState == ConnectionState.waiting) {
                    return _sectionSkeleton('Cargando autor...');
                  }
                  if (userSnap.hasError || !userSnap.hasData) {
                    return const SizedBox.shrink();
                  }
                  return UserCard(user: userSnap.data!);
                },
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Comment>>(
                future: _comments,
                builder: (context, commentSnap) {
                  if (commentSnap.connectionState == ConnectionState.waiting) {
                    return _sectionSkeleton('Cargando comentarios...');
                  }
                  if (commentSnap.hasError) {
                    return const Text('Error al cargar comentarios');
                  }

                  final comments = commentSnap.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Text(
                              'Comentarios',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${comments.length}',
                                style: const TextStyle(
                                  color: Color(0xFF6366F1),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...comments.map((c) => CommentTile(comment: c)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPostCard(Post post) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            post.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            post.body,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionSkeleton(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        ],
      ),
    );
  }
}
