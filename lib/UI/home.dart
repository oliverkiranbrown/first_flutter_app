//import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(10.0),
        //child: SvgPicture.asset('../../assets/img/left-pingu.svg'),
        child: const Image(
          image: AssetImage('../../assets/img/HudlUp_Mock_Double.png'),
        ),
      ),
    );
  }
}
