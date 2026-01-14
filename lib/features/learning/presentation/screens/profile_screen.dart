import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning_app/features/authentication/data/repositories/user_repository.dart';
import 'package:e_learning_app/features/authentication/presentation/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final UserRepository _userRepository = UserRepository();
  bool _isUploading = false;

  // Controller cho dialog đổi tên
  final _nameController = TextEditingController();
  // Controller cho dialog đổi mật khẩu
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmNewPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  Future<void> _showEditNameDialog(String currentName) async {
    _nameController.text = currentName;
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change display name'),
          content: TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(hintText: "Enter new name")),
          actions: <Widget>[
            TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.of(context).pop()),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () async {
                final newName = _nameController.text.trim();
                if (newName.isNotEmpty) {
                  try {
                    await _userRepository.updateDisplayName(newName);
                    if (mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Name updated successfully!')));
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red));
                    }
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showChangePasswordDialog() async {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmNewPasswordController.clear();
    bool isLoading = false;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Change password'),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    TextField(
                        controller: _currentPasswordController,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: "Old password")),
                    const SizedBox(height: 16),
                    TextField(
                        controller: _newPasswordController,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: "New password")),
                    const SizedBox(height: 16),
                    TextField(
                        controller: _confirmNewPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                            labelText: "Confirm new password")),
                  ],
                ),
              ),
              actions: <Widget>[
                if (!isLoading)
                  TextButton(
                      child: const Text('Cancel'),
                      onPressed: () => Navigator.of(context).pop()),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          setStateDialog(() {
                            isLoading = true;
                          });
                          final currentPassword =
                              _currentPasswordController.text;
                          final newPassword = _newPasswordController.text;
                          final confirmPassword =
                              _confirmNewPasswordController.text;

                          if (newPassword != confirmPassword) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'The new password does not match.'),
                                    backgroundColor: Colors.red));
                            setStateDialog(() {
                              isLoading = false;
                            });
                            return;
                          }
                          if (newPassword.isEmpty || currentPassword.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Please enter all the required information.'),
                                    backgroundColor: Colors.red));
                            setStateDialog(() {
                              isLoading = false;
                            });
                            return;
                          }

                          try {
                            await _userRepository.changePassword(
                                currentPassword: currentPassword,
                                newPassword: newPassword);
                            if (mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Password changed successfully!'),
                                      backgroundColor: Colors.green));
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(e
                                          .toString()
                                          .replaceAll("Exception: ", "")),
                                      backgroundColor: Colors.red));
                            }
                          } finally {
                            if (mounted) {
                              setStateDialog(() {
                                isLoading = false;
                              });
                            }
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _changeAvatar() async {
    setState(() {
      _isUploading = true;
    });
    await _userRepository.uploadAvatarAndUpdateProfile();
    if (mounted) {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const LoginScreen()));
      });
      return Scaffold(
          appBar: AppBar(), body: const Center(child: Text("Please log in.")));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your profile')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('User information not found.'));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final photoUrl = userData['photo_url'] as String?;
          final displayName = userData['display_name'] ?? 'No name yet';

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                          ? NetworkImage(photoUrl)
                          : null,
                      child: (photoUrl == null || photoUrl.isEmpty)
                          ? Text(displayName[0].toUpperCase(),
                              style: const TextStyle(fontSize: 50))
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Material(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: _changeAvatar,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: _isUploading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Icon(Icons.edit,
                                    color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _showEditNameDialog(displayName),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(displayName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Icon(Icons.edit, color: Colors.grey.shade600, size: 20),
                    ],
                  ),
                ),
              ),
              Text(userData['email'] ?? '',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey[700])),
              const Divider(height: 32),
              ListTile(
                leading: const Icon(Icons.star, color: Colors.orange),
                title: const Text('Score'),
                trailing: Text('${userData['points'] ?? 0}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              ListTile(
                leading:
                    const Icon(Icons.local_fire_department, color: Colors.red),
                title: const Text('Streak'),
                trailing: Text('${userData['streak'] ?? 0}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}
