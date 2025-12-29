import 'package:flutter/material.dart';
import 'package:kmml/pages/Home.dart';
import 'package:kmml/pages/LoginPage.dart';

class Wellcome extends StatefulWidget {
  const Wellcome({super.key});

  @override
  State<Wellcome> createState() => _WellcomeState();
}

class _WellcomeState extends State<Wellcome> {

  late PageController  _pageController;
  int _curPage = 0;
  @override

  void initState() {
    _pageController = PageController();
    super.initState();
  }


  Widget build(BuildContext context) {
    return Scaffold(
         body: Stack(
           children: [ PageView(
             controller: _pageController,
             onPageChanged: (int index) {
               _curPage = index;
               print("Current Page :" + _curPage.toString());
             },
             children: [
               _makeDecoratedBox("book5.jpg"),
               _makeDecoratedBox("book6.jpg"),

               Container(
                 decoration: BoxDecoration(
                   image: DecorationImage(image: AssetImage("assets/images/book7.jpg"),fit: BoxFit.cover),
                 ),
                 child: Column(
                   children: [
                     Expanded(child:SizedBox()),
                     Container(
                       width: 150,
                       height: 50,
                       decoration: BoxDecoration(
                         gradient: LinearGradient(colors: [Colors.red, Colors.blueAccent],),
                         borderRadius: BorderRadius.circular(25)
                       ),
                       child: ElevatedButton(
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Colors.transparent,
                             shadowColor: Colors.transparent
                           ),
                           onPressed: () {
                             
                             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Loginpage()));
                           } , child: Text("Start",
                         style: TextStyle(
                           color: Colors.white,
                         ),)),
                     ),
                     SizedBox(height: 100,)


                   ],
                 )
               )

             ],
           ),
         ],
         ),


    );

  }
  _makeDecoratedBox(String image) {
    return DecoratedBox(decoration: BoxDecoration(
      image: DecorationImage(
        image: AssetImage("assets/images/$image"),
        fit: BoxFit.cover,
      ),

    ),);
  }
}
