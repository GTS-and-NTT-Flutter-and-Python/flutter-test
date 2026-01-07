import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:kmml/core/providers/product_provider.dart';
import 'package:kmml/core/providers/token_provider.dart';
import 'package:kmml/core/routes/app_routes.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    /// Provider ကို initState မှာ safe ဖြစ်အောင် ခေါ်
    Future.microtask(() {
      final token = context.read<AuthProvider>().token;
      if (token != null && token.isNotEmpty) {
        context.read<ProductProvider>().getProducts(token: token);
      }
    });
  }

  void onSearchChange(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      final token = context.read<AuthProvider>().token;
      if (token == null || token.isEmpty) return;

      context.read<ProductProvider>().getProducts(
        token: token,
        keyword: value,
      );
    });
  }

  Future<void> logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
          (route) => false,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: SizedBox(
          height: 40,
          width: 220,
          child: TextFormField(
            onChanged: onSearchChange,
            decoration: InputDecoration(
              hintText: "Search...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.blue.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          _buildBannerSlider(),
          const SizedBox(height: 10),
          Expanded(
            child: productProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildProductGrid(productProvider.productList),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addProduct);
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
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              "Menu",
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          _drawerItem("Home", Icons.home, () {
            Navigator.pop(context);
          }),
          _drawerItem("Profile", Icons.person, () {
            Navigator.pushNamed(context, AppRoutes.profile);
          }),
          _drawerItem("Orders", Icons.receipt_long, () {
            Navigator.pushNamed(context, AppRoutes.orders);
          }),
          _drawerItem("Graph", Icons.auto_graph, () {
            Navigator.pushNamed(context, AppRoutes.graph);
          }),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => logout(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text("Logout", style: TextStyle(color: Colors.white)),
            ),
          ),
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
    final banners = [
      "assets/images/book1.jpg",
      "assets/images/book2.jpg",
      "assets/images/book3.jpg",
    ];

    return CarouselSlider(
      options: CarouselOptions(height: 250, autoPlay: true),
      items: banners.map((img) {
        return Image.asset(img, fit: BoxFit.cover, width: double.infinity);
      }).toList(),
    );
  }

  Widget _buildProductGrid(List products) {
    if (products.isEmpty) {
      return const Center(
        child: Text(
          "Book Not Found",
          style: TextStyle(fontSize: 18, color: Colors.blue),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final images = product['images'] ?? [];

        return InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.productDetail,
              arguments: product['id'],
            );
          },
          child: Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: images.isNotEmpty
                      ? Image.network(images[0], fit: BoxFit.cover)
                      : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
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
          ),
        );
      },
    );
  }
}
