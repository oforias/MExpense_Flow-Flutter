import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? photoURL;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadUserPhoto();
  }

  Future<void> _loadUserPhoto() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .get();
    setState(() {
      photoURL = doc.data()?['photoURL'];
    });
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() => isUploading = true);

    final file = File(pickedFile.path);
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final ref = FirebaseStorage.instance.ref().child('profile_pictures/$uid.jpg');

    await ref.putFile(file);
    final downloadURL = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'photoURL': downloadURL,
    });

    setState(() {
      photoURL = downloadURL;
      isUploading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile picture updated!')),
    );
  }

  Future<void> _deletePhoto() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'photoURL': '',
    });

    setState(() => photoURL = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile picture removed.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const defaultImage = AssetImage('assets/images/avatar_placeholder.png');
    final image = (photoURL != null && photoURL!.isNotEmpty)
        ? NetworkImage(photoURL!)
        : defaultImage;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundImage: image as ImageProvider<Object>?,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isUploading ? null : _pickAndUploadImage,
              child: const Text('Change Profile Picture'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: isUploading ? null : _deletePhoto,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete Profile Picture'),
            ),
          ],
        ),
      ),
    );
  }
}
