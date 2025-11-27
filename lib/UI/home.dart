//import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // acess events in the firestore

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(10.0),
        //child: SvgPicture.asset('../../assets/img/left-pingu.svg'),
        child: const Image(
          //image: AssetImage('../../assets/img/HudlUp_Mock_Double.png'),
          image: AssetImage('assets/img/HudlUp_Mock_Double.png'),
        ),
      ),
    );
  }
}
