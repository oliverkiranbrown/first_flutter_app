//import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // acess events in the firestore

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    Future<void> loadEvents() async {
      final db = FirebaseFirestore.instance;

      final snapshot = await db.collection("events").get();

      for (var doc in snapshot.docs) {
        print("${doc.id} => ${doc.data()}");
      }
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.all(10.0),
        //child: SvgPicture.asset('../../assets/img/left-pingu.svg'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: () async {
                try {
                  await loadEvents();
                } catch (e, stack) {
                  print("🔥 FIRESTORE ERROR: $e");
                  print("🔥 STACK:\n$stack");
                }
              },
              child: Text('Click me!'),
            ),
            const Image(
              image: AssetImage('../../assets/img/HudlUp_Mock_Double.png'),
            ),
          ],
        ),
      ),
    );
  }
}
