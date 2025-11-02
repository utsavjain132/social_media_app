import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  Future<String?> createPost({
    required String authorId,
    required String authorName,
    required String authorPhotoUrl,
    required String text,
    String imageUrl = '',
  }) async {
    try {
      String postId = _uuid.v4();
      
      PostModel post = PostModel(
        postId: postId,
        authorId: authorId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
        text: text,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('posts')
          .doc(postId)
          .set(post.toJson());

      return null;
    } catch (e) {
      return 'Error creating post: $e';
    }
  }

  Stream<List<PostModel>> getPostsStream() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromJson(doc.data());
      }).toList();
    });
  }

  Stream<List<PostModel>> getUserPostsStream(String userId) {
    return _firestore
        .collection('posts')
        .where('authorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromJson(doc.data());
      }).toList();
    });
  }

  Future<void> toggleLike(String postId, String userId) async {
    DocumentReference postRef = _firestore.collection('posts').doc(postId);
    
    DocumentSnapshot postDoc = await postRef.get();
    List<String> likes = List<String>.from(postDoc.get('likes') ?? []);

    if (likes.contains(userId)) {
      likes.remove(userId);
    } else {
      likes.add(userId);
    }

    await postRef.update({'likes': likes});
  }

  Future<String?> addComment({
    required String postId,
    required String authorId,
    required String authorName,
    required String authorPhotoUrl,
    required String text,
  }) async {
    try {
      String commentId = _uuid.v4();
      
      CommentModel comment = CommentModel(
        commentId: commentId,
        authorId: authorId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
        text: text,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .set(comment.toJson());

      await _firestore.collection('posts').doc(postId).update({
        'commentCount': FieldValue.increment(1),
      });

      return null;
    } catch (e) {
      return 'Error adding comment: $e';
    }
  }

  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CommentModel.fromJson(doc.data());
      }).toList();
    });
  }

  Future<void> deletePost(String postId) async {
    await _firestore.collection('posts').doc(postId).delete();
  }

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    
    QuerySnapshot snapshot = await _firestore
        .collection('users')
        .where('displayName', isGreaterThanOrEqualTo: query)
        .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(10)
        .get();

    return snapshot.docs
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList();
  }

  Future<void> toggleFollow(String currentUserId, String targetUserId) async {
    DocumentReference currentUserRef = 
        _firestore.collection('users').doc(currentUserId);
    DocumentReference targetUserRef = 
        _firestore.collection('users').doc(targetUserId);

    DocumentSnapshot currentUserDoc = await currentUserRef.get();
    List<String> following = 
        List<String>.from(currentUserDoc.get('following') ?? []);

    DocumentSnapshot targetUserDoc = await targetUserRef.get();
    List<String> followers = 
        List<String>.from(targetUserDoc.get('followers') ?? []);

    if (following.contains(targetUserId)) {
      following.remove(targetUserId);
      followers.remove(currentUserId);
    } else {
      following.add(targetUserId);
      followers.add(currentUserId);
    }

    await currentUserRef.update({'following': following});
    await targetUserRef.update({'followers': followers});
  }
}
