import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Controller/transport.dart';
import 'Controller/thongke_controller.dart';
import 'View/transportview.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => transport()),
        ChangeNotifierProvider(create: (_) => ThongKeController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: transportview(),
    );
  }
}