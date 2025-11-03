// import the basic UI elements
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      theme: ThemeData(
        textTheme: GoogleFonts.chewyTextTheme(),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.orange),
        scaffoldBackgroundColor: Colors.orange[100],
      ),
      home: Scaffold(
        appBar: AppBar(
          title: Text('Test App', style: GoogleFonts.chewy()),
          backgroundColor: Colors.amberAccent,
        ),
        body: Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Center(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(200, 80),
                    padding: EdgeInsets.symmetric(vertical: 40, horizontal: 40),
                    shape: StadiumBorder(),
                    side: BorderSide(color: Colors.black, width: 3),
                  ),
                  child: Text('Big button'),
                  onPressed: () {
                    print('button clicked');
                  },
                ),
              ),
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                margin: EdgeInsets.all(50),
                child: Column(
                  children: [
                    Image.asset('assets/SAM_0824.jpg'),
                    Center(
                      child: Text('Hey! I love big long sentences baby!!!'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
