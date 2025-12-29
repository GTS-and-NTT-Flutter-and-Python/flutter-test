import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:kmml/pages/OrderDetailPage.dart';

class Orderpage extends StatefulWidget {
  const Orderpage({super.key});

  @override
  State<Orderpage> createState() => _OrderpageState();
}

class _OrderpageState extends State<Orderpage> {
  final FlutterSecureStorage storage = FlutterSecureStorage();
  List<dynamic> orderList = [];
  bool isLoading = true;

  Future<void> getOrder() async {
    String? token = await storage.read(key: 'access_token');

    final url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/orderList/orders");

    try{
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      final res = jsonDecode(response.body);
      if(res['code'] == 200) {
        setState(() {
          orderList = res['data']['data'];
          isLoading = false;
        });
        print("order : $orderList");
      } else {
        setState(() {
          isLoading = false;
        });
      }
    }catch (e) {
      setState(() {
        isLoading = false;
      });
      print("$e");
    }
  }

  @override
  void initState() {
    super.initState();
    getOrder();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text("Order List",
        style: TextStyle(
          color: Colors.white
        ),),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text("Customer")),
            // DataColumn(label: Text("Email")),
            DataColumn(label: Text("Status")),
            DataColumn(label: Text("Detail")),
          ],
          rows: orderList.map<DataRow>((order) {
            return DataRow(
              cells: [
                // CUSTOMER NAME
                DataCell(
                  Text(
                    order['name'] ?? "-",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),


                // STATUS
                DataCell(
                  Text(
                    order['status'] ?? "-",
                    style: TextStyle(
                      color: order['status'] == "Pending"
                          ? Colors.orange
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // DETAIL BUTTON
                DataCell(
                  IconButton(
                    icon: Icon(Icons.remove_red_eye),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => Orderdetailpage(orderId: order['id'],) ));
                      print("Order ID: ${order['id']}");
                      // go to order detail page
                    },
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),

    );
  }
}
