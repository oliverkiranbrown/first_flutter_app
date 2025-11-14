import 'package:firebase_storage/firebase_storage.dart';

// Points to the root reference
final storageRef = FirebaseStorage.instance.ref();

// Points to "images"
Reference? imagesRef = storageRef.child("images");

// Points to "images/space.jpg"
// Note that you can use variables to create child values
final fileName = "space.jpg";
final spaceRef = imagesRef?.child(fileName);

// File path is "images/space.jpg"
final path = spaceRef?.fullPath;

// File name is "space.jpg"
final name = spaceRef?.name;

// Points to "images"
//imagesRef = spaceRef?.parent;
