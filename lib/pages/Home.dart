import 'dart:convert';
// import 'package:carousel_slider/carousel_slider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// ---- PAGES ----
import 'LoginPage.dart';
import 'AddProductPage.dart';
import 'ProfilePage.dart';
import 'OrderPage.dart';
import 'GraphPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  bool isLoading = true;
  List<dynamic> productList = [];

  // ---------------- LOGOUT ----------------
  Future<void> logout(BuildContext context) async {
    await storage.deleteAll();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => Loginpage() ),
            (route) => false);
  }

  // ---------------- FETCH PRODUCTS ----------------
  Future<void> getProduct() async {
    String? token = await storage.read(key: 'access_token');
    if (token == null) return;

    final url =
    Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/books");

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );

      final res = jsonDecode(response.body);
      if (res['code'] == 200) {
        setState(() {
          productList = res['data']['data'];
          isLoading = false;
        });
      } else {
        isLoading = false;
      }
    } catch (e) {
      isLoading = false;
    }
  }

  @override
  void initState() {
    super.initState();
    getProduct();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: const Text("Home Page", style: TextStyle(color: Colors.white),),
        centerTitle: true,
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          _buildBannerSlider(),
          const SizedBox(height: 10),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildProductGrid(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) =>  Addproductpage() ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.blue),
            child: const Text(
              "Menu",
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _drawerItem("Home", Icons.home, () {
            Navigator.pop(context);
          }),
          _drawerItem("Profile", Icons.person, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) =>  Profilepage()),
            );
          }),
          _drawerItem("Add Product", Icons.add_box, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Addproductpage()),
            );
          }),
          _drawerItem("Orders", Icons.receipt_long, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Orderpage()),
            );
          }),
          _drawerItem("Orders Graph", Icons.auto_graph, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Graphpage()),
            );
          }),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text(
                "Logout",
                style: TextStyle(color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }

  ListTile _drawerItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }

  Widget _buildBannerSlider() {
    List<String> banners = [
      "assets/images/book1.jpg",
      "assets/images/book2.jpg",
      "assets/images/book3.jpg",
    ];

    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        autoPlay: true,
        viewportFraction: 1,
      ),
      items: banners.map((img) {
        return Image.asset(
          img,
          fit: BoxFit.cover,
          width: double.infinity,
        );
      }).toList(),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.6,
      ),
      itemCount: productList.length,
      itemBuilder: (context, index) {
        final product = productList[index];
        final List images = product['images'] ?? [];

        return Card(
          elevation: 3,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // IMAGE
              SizedBox(
                height: 120,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
                  child: images.isNotEmpty
                      ?  CarouselSlider(
                    options: CarouselOptions(
                      autoPlay: true,
                      viewportFraction: 1.0,
                    ),
                    items: images.map<Widget>((image) {
                      return Image.network(
                        image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      );
                    }).toList(),
                  )

                      : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  product['title'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  "${product['price']} Ks",
                  style: const TextStyle(color: Colors.green),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
