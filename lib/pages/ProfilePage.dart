    import 'dart:convert';
    import 'package:flutter/material.dart';
    import 'package:flutter_secure_storage/flutter_secure_storage.dart';
    import 'package:http/http.dart' as http;

    class Profilepage extends StatefulWidget {
      const Profilepage({super.key});

      @override
      State<Profilepage> createState() => _ProfilepageState();
    }

    class _ProfilepageState extends State<Profilepage> {
      final FlutterSecureStorage storage = const FlutterSecureStorage();

      Map<String, dynamic>? profileData;
      bool isLoading = true;

      // 🔹 API CALL
      Future<void> getProfile() async {
        String? token = await storage.read(key: 'access_token');

        if (token == null) {
          print("No token found");
          return;
        }

        final url = Uri.parse(
            "https://book.kyawmgmglwin.site:5000/api/v1/admin/profile");

        try {
          final response = await http.get(
            url,
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            },
          );

          print("STATUS: ${response.statusCode}");
          print("BODY: ${response.body}['code']");

          final data = jsonDecode(response.body);
          print("code : ${data['code']}");
          if (data['code'] == 200) {

            setState(() {
              profileData =   data['data'];
              isLoading = false;
            });
          } else {
            setState(() {
              isLoading = false;
            });
            print("Failed to load profile");
          }
        } catch (e) {
          setState(() {
            isLoading = false;
          });
          print("Error: $e");
        }
      }

      // 🔹 API ကို page စဖွင့်တာနဲ့ ခေါ်
      @override
      void initState() {
        super.initState();
        getProfile();
      }

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            backgroundColor: Colors.blue,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              "Profile",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // 🔹 BODY
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : profileData == null
              ? const Center(child: Text("No Profile Data"))
              : Center( // ⭐ အရေးကြီး
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                // mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 20,),
                  // 🔹 PROFILE IMAGE
                  Container(
                    width: 140,
                    height: 140,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage(
                            "assets/images/aboutme2.jpg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 🔹 NAME
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Name : ",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        profileData!['userName'] ?? "Kyaw Mg Mg Lwin",
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // 🔹 EMAIL
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Email : ",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        profileData!['email'] ?? "test@gmail.com",
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Role :", style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),),
                      Text(
                        profileData!['role'] ?? "unknow",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      }
    }
