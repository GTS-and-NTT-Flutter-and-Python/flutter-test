import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:kmml/core/providers/token_provider.dart';
import 'package:provider/provider.dart';

class Orderdetailpage extends StatefulWidget {
  final dynamic orderId;
  const Orderdetailpage({super.key, required this.orderId});

  @override
  State<Orderdetailpage> createState() => _OrderdetailpageState();
}

class _OrderdetailpageState extends State<Orderdetailpage> {
  Map<String, dynamic> orderDetail = {};
  List<dynamic>orderItems  = [];
  bool isLoading = true;

  String formatDate(String isoDate) {
    DateTime dateTime = DateTime.parse(isoDate).toLocal();

    return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
  }


  Future<void> getOrderDetail() async {
    String? token = context.read<AuthProvider>().token;
    print("Token $token");
    print("Token ${widget.orderId}");

    try{
      final url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/orderList/orders/${widget.orderId}");
        final response = await http.get(
          url,
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        );
        final res = jsonDecode(response.body);
        print("res $res");
        if(res['code'] == 200) {
          setState(() {
            orderDetail = res['data'];
            orderItems = res['data']['items'];
            isLoading = false;
          });
          print("Detail : $orderDetail");
        } else {
          setState(() {
            isLoading = false;
          });
        }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("$e");
    }

  }

  @override
  void initState() {
    super.initState();
    getOrderDetail();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Order Detail",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow("Name", orderDetail['name']),
                  _infoRow("Phone", orderDetail['phone']),
                  _infoRow("Email", orderDetail['email']),
                  _infoRow("Address", orderDetail['address']),
                  _infoRow("Status", orderDetail['status']),
                  _infoRow(
                    "Order Date",
                    formatDate(orderDetail['created_at']),
                  ),
                  const Divider(),
                  _infoRow(
                    "Total",
                    "${orderDetail['total']} Ks",
                    isBold: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          /// 🔹 ITEMS TITLE
          const Text(
            "Order Items",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          /// 🔹 ITEMS LIST
          ...orderItems.map(
                (item) => Card(
              child: ListTile(
                title: Text(item['name']),
                subtitle: Text(
                  "Qty: ${item['quantity']} x ${item['price']} Ks",
                ),
                trailing: Text(
                  "${item['subtotal']} Ks",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              "$title :",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
