import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // optional

// Note: firestore is used to dump big BLOB files (large binary objects)
// Meanwhile, Firebase is used to store the filepaths TO those blobs in storage
// You have to pay to use storage. You don't have to pay to use Firestore.
// Therefore, I'll try uploading events and getting some kind of personal view
// using firestore instead of firebase storage.

class PhotoUpload extends StatefulWidget {
  @override
  _ProfilePhotoWidgetState createState() => _ProfilePhotoWidgetState();
}

class _ProfilePhotoWidgetState extends State<PhotoUpload> {
  String? _downloadUrl;
  bool _uploading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadExistingPhoto();
  }

  Future<void> _loadExistingPhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Try to get download URL directly from Storage path:
    try {
      final ref = FirebaseStorage.instance.ref().child(
        'user_uploads/${user.uid}/profile.jpg',
      );
      final url = await ref.getDownloadURL();
      setState(() => _downloadUrl = url);
    } catch (e) {
      // file may not exist — ignore
    }
  }

  Future<void> _pickAndUpload() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Not signed in')));
      return;
    }

    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
    );
    if (picked == null) return;

    //final file = File(picked.path);
    final bytes = await picked.readAsBytes();

    final storageRef = FirebaseStorage.instance.ref().child(
      'user_uploads/${user.uid}/profile.jpg',
    );

    print('Starting upload to: ${storageRef.fullPath}'); // Log the target path

    setState(() => _uploading = true);
    try {
      final uploadTask = storageRef.putData(bytes);

      uploadTask.snapshotEvents.listen((snapshot) {
        switch (snapshot.state) {
          case TaskState.running:
            final progress = snapshot.bytesTransferred / (snapshot.totalBytes);
            print(
              "Upload is RUNNING: ${progress * 100}% complete. Bytes: ${snapshot.bytesTransferred}/${snapshot.totalBytes}",
            );
            // You can setState with progress here if you want a progress bar
            break;
          case TaskState.paused:
            print("Upload is PAUSED.");
            break;
          case TaskState.canceled:
            print("Upload was CANCELED.");
            break;
          case TaskState.error:
            print(
              "Upload encountered an ERROR: ${TaskState.error}",
            ); // This is crucial!
            // You might want to display an error message here too
            break;
          case TaskState.success:
            print("Upload SUCCESSFUL.");
            break;
        }
      });

      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();

      print('The URL isL ${url}');

      setState(() {
        _downloadUrl = url;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload complete')));
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: ${e.message}')));
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = _downloadUrl != null
        ? Image.network(_downloadUrl!, fit: BoxFit.cover)
        : Icon(Icons.account_circle_rounded, size: 120);

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SizedBox(width: 140, height: 140, child: ClipOval(child: display)),
        const SizedBox(height: 12),
        _uploading
            ? CircularProgressIndicator()
            : ElevatedButton.icon(
                icon: Icon(Icons.upload),
                label: Text('Upload / Replace Photo'),
                onPressed: _pickAndUpload,
              ),
        SizedBox(width: 140, height: 40),
        RichText(
          text: TextSpan(
            text: 'Log Out',
            style: DefaultTextStyle.of(context).style.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, '/login');
              },
          ),
        ),
      ],
    );
  }
}
