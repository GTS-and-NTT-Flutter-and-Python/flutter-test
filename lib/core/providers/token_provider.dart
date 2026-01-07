import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decode/jwt_decode.dart';

class AuthProvider extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  String? _token;

  bool get isAuthenticated  => _token != null;
  String? get token => _token;

  Future<bool>  login(String email , String password) async {
    // final url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/admin/login",);
    final url = Uri.parse("http://192.168.1.13:5000/api/v1/admin/login",);

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: {
        "email" : email,
        "password" : password
      }
    );

    final data = jsonDecode(response.body);

    if(data['code'] == 200) {
      _token = data['data']['token'];
      await _storage.write(key: 'access_token', value: _token);
      notifyListeners();
      return true;
    }
      return false;
  }

  Future<bool> tryAutoLogin() async {
    final storedToken =
        await _storage.read(key: 'access_token');

    if(storedToken == null) return false;
      print("tokenProvider : $storedToken");


    if(Jwt.isExpired(storedToken)) {
      await logout();
      return false;
    }
    _token = storedToken;
    notifyListeners();
    return true;
  }

  Future<void > logout() async {
    _token == null;
    await _storage.deleteAll();
    notifyListeners();
  }

}