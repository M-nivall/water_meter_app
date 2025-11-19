import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/sign_in_page.dart';
import 'screens/splash_screen.dart';
import 'screens/dashboard_page.dart';
import 'screens/recording_meter/customers_page.dart';
import 'screens/invoice/invoice_page.dart';
import 'screens/payment/payment_page.dart';
import 'screens/payment/post_payment_page.dart';
import 'services/auth_provider.dart';
import 'services/api_service.dart';

void main() {
  runApp(const WaterMeterApp());
}

class WaterMeterApp extends StatelessWidget {
  const WaterMeterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        Provider(create: (_) => ApiService()),
      ],
      child: MaterialApp(
        title: 'Water Meter App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          textTheme: const TextTheme(
            displayLarge: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
            displayMedium: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
            displaySmall: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
            headlineLarge: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
            headlineMedium: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
            headlineSmall: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
            titleLarge: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
            titleMedium: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
            titleSmall: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
            bodyLarge: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
            bodyMedium: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
            bodySmall: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
            labelLarge: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
            labelMedium: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
            labelSmall: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        // Make SplashScreen the initial page
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/signin': (context) => SignInPage(),
          '/dashboard': (context) => const DashboardPage(),
          '/record': (context) => const RecordCustomersPage(),
          '/invoice': (context) => const InvoiceSummaryPage(),
          '/payment': (context) => PaymentPage(
            invoice: ModalRoute.of(context)!.settings.arguments as Invoice,
          ),
          '/post-payment': (context) => PostPaymentPage(
            invoice: Invoice.dummy(),
            amount: 0.0,
            paymentMethod: 'Credit Card',
          ),
        },
      ),
    );
  }
}
