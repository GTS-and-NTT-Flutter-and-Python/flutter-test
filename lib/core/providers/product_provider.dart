import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class ProductProvider extends ChangeNotifier{
  List productList = [];
  bool isLoading = false;

  Future<void> getProducts( {String? keyword, required String token}) async {
    isLoading = true;
    notifyListeners();
    Uri url;
    
    if(keyword == null || keyword.isEmpty) {
      // url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/books");
      url = Uri.parse("http://192.168.1.13:5000/api/v1/books");
    } else {
      url = Uri.parse("http://192.168.1.13:5000/api/v1/books",
      ).replace(queryParameters: {
        'title' : keyword
      });
    }

    try{
      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
        }
      );

      final res = jsonDecode(response.body);
      if(res['code'] == 200) {
        productList = res['data']['data'];
        isLoading = false;
        notifyListeners();
      } else if(res['code'] == 404) {
        productList = [];
        isLoading = false;
        notifyListeners();
      } else {
        productList = [];
        isLoading = false;
        notifyListeners();
      }
    }catch(e) {
      productList = [];
      isLoading = false;
      debugPrint("Product error: $e");
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }

  }
}