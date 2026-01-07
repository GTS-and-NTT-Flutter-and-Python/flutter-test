import 'package:flutter/material.dart';

class Productdeatilpage extends StatefulWidget {
  final dynamic productId;
  const Productdeatilpage({super.key, required this.productId});

  @override
  State<Productdeatilpage> createState() => _ProductdeatilpageState();
}

class _ProductdeatilpageState extends State<Productdeatilpage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text("Product Detail",
        style: TextStyle(
          color: Colors.white
        ),),
      ),
      body: Center(
        child: Text(
          "${widget.productId}",
          style: TextStyle(
            color: Colors.blue,
            fontSize: 30,
            fontWeight: FontWeight.bold
          ),
        ),
      ),
    );
  }
}
