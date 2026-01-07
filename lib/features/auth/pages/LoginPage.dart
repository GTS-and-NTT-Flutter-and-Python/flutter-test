import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_swiper_plus/flutter_swiper_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kmml/core/routes/app_routes.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:kmml/core/providers/token_provider.dart';
import 'package:provider/provider.dart';


class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool  isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final storage = FlutterSecureStorage();

  @override
  // Future<void> loginUser() async {
  //
  //   if(isLoading) return;
  //
  //   setState(() {
  //     isLoading = true;
  //   });
  //   final url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/admin/login");
  //
  //   try {
  //     final response = await http.post(
  //         url,
  //       headers: {
  //         "Content-Type": "application/x-www-form-urlencoded",
  //       },
  //       body:{
  //         "email" : emailController.text,
  //         "password" : passwordController.text,
  //       },
  //     );
  //     final responseData = jsonDecode(response.body);
  //     print("Data : $responseData");
  //     if(responseData['code'] == 200) {
  //
  //       final accessToken = responseData['data']['token'];
  //       await storage.write(key: 'access_token', value: accessToken);
  //
  //
  //       showToast("login success", success: true);
  //
  //       Navigator.pushReplacementNamed(
  //         context,
  //        AppRoutes.home
  //       );
  //
  //     }else {
  //
  //       showToast("login error", success: false);
  //     }
  //   }catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error: $e")),
  //     );
  //   } finally {
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }

  Future<void> loginUser() async {
    if(isLoading) return;

    setState(() {
      isLoading = true;
    });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.login(emailController.text, passwordController.text);

      if(success) {
        showToast("login success", success: true);
        Navigator.pushReplacementNamed(context,  AppRoutes.home);

      }else {
        showToast("login error", success: false);

      }

      setState(() {
        isLoading = false;
      });
  }

  void showToast(String message, {bool success = true}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 2, // important for iOS / Web
      backgroundColor: success ? Colors.green : Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }


  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          FadeInDown(
            duration: Duration(seconds: 2),
            child: Text("Login", style: TextStyle(
              color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 30
            ),),
          ),
          SizedBox( height: 40,),
          Center(
            child: SizedBox(
            width: 300,
              child: Form(
                key: _formKey,
                child: Column(

                  children: [
                    FadeInLeft(
                      child: TextFormField(
                        controller: emailController,
                        validator: (value) {
                          if(value == null || value.isEmpty) {
                            return "Email မဖြည့်ရသေးပါ";
                          }
                          return null;
                        },
                        style: TextStyle(color: Colors.black),
                        decoration: InputDecoration(
                            labelText: "Email",
                            labelStyle: TextStyle(
                              color: Colors.blue
                            ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),

                            ),
                        ),
                      ),

                    SizedBox(height: 30,),
                    FadeInRight(
                      child: TextFormField(
                        obscureText: true,
                        controller: passwordController,
                        validator: (value) {
                          if(value == null || value.isEmpty) {
                            return "Password မဖြည့်ရသေးပါ";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                            labelText: "Password",
                            labelStyle: TextStyle(color: Colors.blue),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey, width: 2),
                              borderRadius: BorderRadius.circular(10)
                            ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(10)
                          )
                        ),
                      ),
                    ),
                    SizedBox(height: 30,),
                    Row(
                      // mainAxisAlignment: MainAxisAlignment.end,
                      children: [

                        FadeInLeft(
                          child: TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, AppRoutes.register);
                              }, child: Text("Sing Up",
                          style: TextStyle(
                            color: Colors.blue, fontSize: 20,
                            decoration: TextDecoration.underline
                          ),)),
                        ),
                        Spacer(),
                        FadeInRight(
                          child: SizedBox(
                            width: 130,
                            height: 40,
                            child :ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: isLoading ? null : () {
                                if(_formKey.currentState!.validate()) {
                                  loginUser();
                                }
                                },
                              child: isLoading
                                  ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : Text(
                                "Login",
                                style: TextStyle(fontSize: 18.0),
                              ),
                            ),
                          ),
                        ),

                      ],
                    )
                  ],
                ),
              ),
            ),
          )
        ],
      )),
    );
  }
}
