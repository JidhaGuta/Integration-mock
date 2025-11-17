import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TelebirrPaymentScreen(),
    );
  }
}

class TelebirrPaymentScreen extends StatefulWidget {
  @override
  _TelebirrPaymentScreenState createState() => _TelebirrPaymentScreenState();
}

class _TelebirrPaymentScreenState extends State<TelebirrPaymentScreen> {
  bool loading = false;

  // Your Telebirr credentials
  final String merchantAppId = "1527177432550406";
  final String fabricAppId = "c4182ef8-9249-458a-985e-06d191f4d505";
  final String shortCode = "642543";
  final String appSecret = "fad0f06383c6297f545876694b974599";

  // Your Telebirr gateway API
  final String apiUrl =
      "https://developerportal.ethiotelebirr.et:38443/apiaccess/payment/gateway";

  Future<void> payWithTelebirr() async {
    setState(() => loading = true);

    Dio dio = Dio();

    // Allow self-signed/bad certificates for Telebirr sandbox
    (dio.httpClientAdapter as dynamic).onHttpClientCreate = (client) {
      client.badCertificateCallback = (cert, host, port) => true;
      return client;
    };

    try {
      Map<String, dynamic> data = {
        "merchantAppId": merchantAppId,
        "fabricAppId": fabricAppId,
        "shortCode": shortCode,
        "subject": "Test Payment",
        "amount": "10",
        "notifyUrl": "https://example.com/notify",
        "returnUrl": "https://example.com/return",
        "appSecret": appSecret,
      };

      Response response = await dio.post(apiUrl, data: data);

      print("Telebirr Response => ${response.data}");

      if (response.data["success"] == true) {
        String url = response.data["data"]["paymentUrl"];

        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        } else {
          throw "Could not launch Telebirr payment URL";
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failure: ${response.data["message"]}")),
        );
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("A network error occurred.")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Telebirr Payment Demo")),
      body: Center(
        child: loading
            ? CircularProgressIndicator()
            : ElevatedButton(
                onPressed: payWithTelebirr,
                child: Text("Pay 10 ETB with Telebirr"),
              ),
      ),
    );
  }
}
