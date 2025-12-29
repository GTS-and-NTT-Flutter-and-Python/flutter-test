import 'package:flutter/material.dart';
import 'package:kmml/pages/Fleshpage.dart';
import 'package:kmml/pages/Home.dart';
import 'package:kmml/pages/Index.dart';

void main() {
  runApp(Test());
}

class Test extends StatelessWidget {
  const Test({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue,
        )
      ),
      home: Fleshpage(),
      // routes: {
      //   "/":(context) => Index(),
      //   "/home":(context) => Home()
      // }
    );
        }
}




