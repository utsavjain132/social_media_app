import 'dart:io';
import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class PostProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<String?> createPost({
    required String authorId,
    required String authorName,
    required String authorPhotoUrl,
    required String text,
    File? imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    String imageUrl = '';
    
    if (imageFile != null) {
      String? uploadedUrl = await _storageService.uploadPostImage(
        imageFile,
        authorId,
      );
      
      if (uploadedUrl != null) {
        imageUrl = uploadedUrl;
      } else {
        _isLoading = false;
        notifyListeners();
        return 'Failed to upload image';
      }
    }

    String? error = await _firestoreService.createPost(
      authorId: authorId,
      authorName: authorName,
      authorPhotoUrl: authorPhotoUrl,
      text: text,
      imageUrl: imageUrl,
    );

    _isLoading = false;
    notifyListeners();
    return error;
  }

  Future<void> toggleLike(String postId, String userId) async {
    await _firestoreService.toggleLike(postId, userId);
  }

  Future<String?> addComment({
    required String postId,
    required String authorId,
    required String authorName,
    required String authorPhotoUrl,
    required String text,
  }) async {
    return await _firestoreService.addComment(
      postId: postId,
      authorId: authorId,
      authorName: authorName,
      authorPhotoUrl: authorPhotoUrl,
      text: text,
    );
  }

  Future<void> deletePost(String postId) async {
    await _firestoreService.deletePost(postId);
  }
}
