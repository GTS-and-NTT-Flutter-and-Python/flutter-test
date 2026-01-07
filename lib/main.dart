import 'package:flutter/material.dart';
import 'package:kmml/core/providers/product_provider.dart';
import 'package:kmml/core/providers/token_provider.dart';
import 'package:kmml/core/routes/app_routes.dart';
import 'package:kmml/features/auth/auth_index.dart';
import 'package:kmml/features/graph/pages/GraphPage.dart';
import 'package:kmml/features/home/home_index.dart';
import 'package:kmml/features/orders/orders_index.dart';
import 'package:kmml/features/products/products_index.dart';
import 'package:kmml/features/profile/profile_index.dart';
import 'package:kmml/features/wellcome/wellcome_index.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(providers: [
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
      ),
      ChangeNotifierProvider(
        create: (_) => ProductProvider(),
      ),
    ],
    child: Test(),
    ),
  );
}

class Test extends StatelessWidget {
  const Test({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: AppRoutes.flesh,
      routes: {
        AppRoutes.root: (_) => Loginpage(),
        AppRoutes.flesh: (_) => Fleshpage(),
        AppRoutes.wellcome: (_) => Wellcome(),
        AppRoutes.login: (_) => Loginpage(),
        AppRoutes.register: (_) => Registerpage(),
        AppRoutes.home: (_) => HomePage(),
        AppRoutes.profile: (_) => Profilepage(),
        AppRoutes.addProduct: (_) => Addproductpage(),
        AppRoutes.orders: (_) => Orderpage(),
        // AppRoutes.orderDetail: (_) => Orderdetailpage(orderId: null),
        AppRoutes.graph: (_) => Graphpage(),

      },
      onGenerateRoute: (setting) {
        if(setting.name == AppRoutes.orderDetail) {
            final orderId = setting.arguments as int;

            return MaterialPageRoute(builder: (_) => Orderdetailpage(orderId: orderId),);
        }else if(setting.name == AppRoutes.productDetail) {
          final productId = setting.arguments as int;
          
          return MaterialPageRoute(builder: (_) => Productdeatilpage(productId: productId),);
        }
        return null;
      },
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue,
        )
      ),
      // routes: {
      //   "/":(context) => Index(),
      //   "/home":(context) => Home()
      // }
    );
        }
}




