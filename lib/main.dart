import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voice_calling_agent/screens/abandoned_cart_analytics.dart';
import 'controller/cart_controller.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final cartController = CartController();
  await cartController.init();

  runApp(MyApp(cartController: cartController));
}

class MyApp extends StatelessWidget {
  final CartController cartController;

  const MyApp({Key? key, required this.cartController}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider.value(value: cartController)],
      child: MaterialApp(
        title: 'Style Store',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Poppins',
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => HomeScreen(),
          '/cart': (context) => CartScreen(),
          '/analytics': (context) => AbandonedCartAnalytics(),
        },
      ),
    );
  }
}
