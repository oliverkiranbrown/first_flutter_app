import 'package:flutter/services.dart' show rootBundle;
import 'dart:math';
import 'dart:core';
import 'dart:async';

Future<String> generateUsername() async {
  // Load the CSV file as a string
  final csvString = await rootBundle.loadString('../../assets/words.csv');

  // Split by line breaks
  final words = csvString.split('\n').map((line) => line.trim()).toList();
  var rand = Random();
  var idx = <int>{}; // set to avoid duplicates

  while (idx.length < 3) {
    idx.add(rand.nextInt(words.length));
  }

  List usernameList = idx.map((i) => words[i]).toList();

  return "${usernameList.join("-")}";
}
