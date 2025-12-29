import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kmml/pages/Wellcome.dart';

class Fleshpage extends StatefulWidget {
  const Fleshpage({super.key});

  @override
  State<Fleshpage> createState() => _FleshpageState();
}

class _FleshpageState extends State<Fleshpage> {
  @override
  double space = 40.0;
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZoomIn(duration: Duration(seconds: 3) ,child:  _getLogo()),

              SizedBox(height: space,),
              FadeInUp( duration: Duration(seconds: 2),child: _getTitle()),
              SizedBox(height: space,),
              FadeIn(child: _getCircular(),
              delay: Duration(seconds: 3),
              duration: Duration(seconds: 1),
              ).heartBeat(
                duration: Duration(seconds: 5),
                delay: Duration(seconds: 1)
              ),
              SizedBox(height: space,),
              FadeInLeft(duration: Duration(seconds: 2), child: _getText(),),
              SizedBox(height: space,),

              BounceIn( duration: Duration(seconds: 2),child: _getDownloadButton())
            ],
          ),
        ),
      ),
    );
  }
  _getLogo() {
    return SizedBox(
      width: 120,
      height: 120,
      child: Image(image: AssetImage("assets/images/logo.png")).heartBeat(
        delay: Duration(seconds: 3),
        duration: Duration(seconds: 2)
      ),

    );
  }
  _getTitle() {
    return Text("Color Media", style: GoogleFonts.exo2(
      textStyle: TextStyle(
        color: Colors.blue, fontSize: 30.0, fontWeight: FontWeight.bold
      )
    )
    );
  }
  _getCircular() {
    return  CircularProgressIndicator(
      color: Colors.blue,
      backgroundColor: Colors.white,
    ).bounce(delay: Duration(seconds: 4), duration: Duration(seconds: 2) );
  }

  _getText() {
    return Text("လုပ်ဆောင်နေသည် ခနစောင့်ပေးပါ", style: GoogleFonts.padauk(
      textStyle: TextStyle(
        color: Colors.blue
      )
    ),


    );
  }

  _getDownloadButton() {
    return ElevatedButton.icon(onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => Wellcome()));
    } ,
        style: ElevatedButton.styleFrom(
          elevation: 3,
          backgroundColor: Colors.blue
        ),
        icon: Icon(Icons.download, color: Colors.white, ),
        label: Text("Download",
    style: TextStyle(
      color: Colors.white
    ),));
  }
}
