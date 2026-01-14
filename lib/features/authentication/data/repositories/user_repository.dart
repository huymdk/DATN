import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Cho phép người dùng chọn ảnh từ thư viện, tải lên Firebase Storage,
  /// và cập nhật lại URL ảnh đại diện trong Firestore và Firebase Auth.
  Future<String?> uploadAvatarAndUpdateProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      print("Người dùng chưa đăng nhập, không thể upload ảnh.");
      return null;
    }

    try {
      final picker = ImagePicker();
      final XFile? imageFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (imageFile == null) {
        print("Người dùng đã hủy chọn ảnh.");
        return null;
      }

      final ref = _storage.ref('avatars/${user.uid}.jpg');
      await ref.putFile(File(imageFile.path));
      final photoURL = await ref.getDownloadURL();

      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({'photo_url': photoURL});
      await user.updatePhotoURL(photoURL);

      print("Upload và cập nhật ảnh đại diện thành công.");
      return photoURL;
    } catch (e) {
      print("Lỗi trong quá trình upload ảnh: $e");
      return null;
    }
  }

  /// Kiểm tra và tạo user document nếu chưa tồn tại.
  Future<void> checkAndCreateUserDocument() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userDocRef = _firestore.collection('users').doc(user.uid);
    final doc = await userDocRef.get();

    if (!doc.exists) {
      await userDocRef.set({
        'uid': user.uid,
        'email': user.email,
        'display_name':
            user.displayName ?? user.email?.split('@')[0] ?? 'New User',
        'created_at': Timestamp.now(),
        'points': 0,
        'streak': 0,
        'last_login': Timestamp.now(),
        'photo_url': user.photoURL ?? '',
      });
      print('Đã tạo document mới cho user: ${user.uid}');
    }
  }

  /// Cập nhật tên hiển thị của người dùng trên cả Firestore và Firebase Auth.
  Future<void> updateDisplayName(String newDisplayName) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await user.updateDisplayName(newDisplayName);
      await _firestore.collection('users').doc(user.uid).update({
        'display_name': newDisplayName,
      });
      print("Cập nhật tên hiển thị thành công.");
    } catch (e) {
      print("Lỗi khi cập nhật tên hiển thị: $e");
      throw Exception('Không thể cập nhật tên. Vui lòng thử lại.');
    }
  }

  /// Thay đổi mật khẩu cho người dùng đang đăng nhập.
  /// Yêu cầu mật khẩu cũ để xác thực lại danh tính.
  Future<void> changePassword(
      {required String currentPassword, required String newPassword}) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw Exception("Người dùng chưa đăng nhập hoặc không có email.");
    }

    try {
      // 1. Tạo "chứng thực" từ email và mật khẩu cũ
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      // 2. Yêu cầu người dùng xác thực lại bằng chứng thực đó
      await user.reauthenticateWithCredential(credential);

      // 3. Nếu xác thực lại thành công, tiến hành đổi mật khẩu mới
      await user.updatePassword(newPassword);

      print("Đổi mật khẩu thành công.");
    } on FirebaseAuthException catch (e) {
      // Bắt các lỗi phổ biến và đưa ra thông báo thân thiện
      if (e.code == 'wrong-password') {
        throw Exception('Mật khẩu cũ không chính xác.');
      } else if (e.code == 'weak-password') {
        throw Exception('Mật khẩu mới phải có ít nhất 6 ký tự.');
      } else {
        throw Exception('Đã có lỗi xảy ra. Vui lòng thử lại.');
      }
    } catch (e) {
      print("LỖI GỐC KHI ĐỔI MẬT KHẨU: $e");
      throw Exception('Không thể đổi mật khẩu, vui lòng thử lại sau.');
    }
  }
}
