import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:kmml/pages/LoginPage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
class Registerpage extends StatefulWidget {
  const Registerpage({super.key});

  @override
  State<Registerpage> createState() => _RegisterpageState();
}

class _RegisterpageState extends State<Registerpage> {
  @override
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  // final TextEditingController roleController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  
  Future<void> registerUser() async {
    if(isLoading) return;

    setState(() {
      isLoading = true;
    });

    final url = Uri.parse(
        "https://book.kyawmgmglwin.site:5000/api/v1/admin/register");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "userName": userNameController.text,
          // "role": roleController.text,
          "email": emailController.text,
          "password": passwordController.text,
        }),
      );
      final responseData = jsonDecode(response.body);
      if (responseData['code'] == 200) {
        showToast("Account registered", success: true);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Loginpage()));
      } else {
        showToast("Register Error", success: false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }finally{
      setState(() {
        isLoading = false;
      });
    }
  }

  void showToast(String message, {bool success = true})   {
      Fluttertoast.showToast(msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        timeInSecForIosWeb: 2,
        backgroundColor: success ? Colors.green : Colors.red,
        textColor: Colors.white,
        fontSize: 16.0
      );
  }
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                child: Text("Register", style:
                  TextStyle(
                    color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 30
                  ),),
              ),
                SizedBox(height: 40,),
                Center(
                child: SizedBox(
                  width: 300,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        FadeInLeft(
                          child: TextFormField(
                            style: TextStyle(
                              color: Colors.black
                            ),
                            controller: userNameController,
                            validator: (value) {
                              if(value == null || value.isEmpty) {
                                return "User Name ဖြည့်ပါ";
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              labelText: "User Name",
                              labelStyle: TextStyle(
                                color: Colors.blue
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey, width: 2)
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blue, width: 2),
                                borderRadius: BorderRadius.circular(12)
                              )
                            ),
                          ),
                        ),
                        SizedBox(height: 20,),
                        // FadeInRight(
                        //   child: TextFormField(
                        //     style: TextStyle(
                        //       color: Colors.black
                        //     ),
                        //     controller: roleController,
                        //     validator: (value) {
                        //       if(value == null || value.isEmpty) {
                        //         return "Role ဖြည့်ပါ";
                        //       }
                        //       return null;
                        //     },
                        //     decoration: InputDecoration(
                        //       labelText: "Role",
                        //       labelStyle: TextStyle(
                        //         color: Colors.blue
                        //       ),
                        //       enabledBorder: OutlineInputBorder(
                        //         borderSide: BorderSide(color: Colors.grey, width: 2),
                        //         borderRadius: BorderRadius.circular(12)
                        //       ),
                        //       focusedBorder: OutlineInputBorder(
                        //         borderRadius: BorderRadius.circular(12),
                        //         borderSide: BorderSide(color: Colors.blue, width: 2)
                        //       )
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(height: 20,),
                        FadeInLeft(
                            child: TextFormField(
                              style: TextStyle(
                                color: Colors.black
                            ),
                            controller: emailController,
                            validator: (value) {
                                if(value == null || value.isEmpty) {
                                  return "Email ဖြည့်ပါ";
                                }
                                return null;
                            },
                            decoration: InputDecoration(
                                labelText: "Email",
                                labelStyle: TextStyle(
                                    color: Colors.blue
                                ),
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey, width: 2)
                                ),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.blue, width: 2),
                                    borderRadius: BorderRadius.circular(12)
                                )
                            ),
                          ),
                        ),
                        SizedBox(height: 20,),
                        FadeInRight(
                          child: TextFormField(
                            obscureText: true,
                            style: TextStyle(
                                color: Colors.black
                            ),
                            controller: passwordController,
                            validator: (value) { 
                              if(value == null || value.isEmpty) {
                                return "Password ဖြည့်ပါ";
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                                labelText: "Password",
                                labelStyle: TextStyle(
                                    color: Colors.blue
                                ),
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey, width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: Colors.blue, width: 2),
                                    borderRadius: BorderRadius.circular(12)
                                )
                            ),
                          ),
                        ),
                        SizedBox(height: 50,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FadeInLeft(
                              child: TextButton(
                                  onPressed: () {
                                    Navigator.push(context, MaterialPageRoute(builder: (context) => Loginpage()));
                                  }, child: Text("Login",
                                style: TextStyle(
                                  decoration: TextDecoration.underline,
                                  color: Colors.blue,
                                  fontSize: 18.0,
                                ),)),
                            ),
                            Spacer(),
                            FadeInRight(
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white
                                  ),
                                  onPressed: isLoading ? null :
                                      () {
                                    if(_formKey.currentState!.validate()){
                                      registerUser();
                                    }
                                      } ,
                                  child: isLoading ?
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ) : Text("Register",
                                  style: TextStyle(
                                    fontSize: 18.0
                                  ),)
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                ),
                ),

            ],
          )
      )
    );
  }
}
