import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/provider/globalProvider.dart';
import 'package:shop_app/screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final provider = Global_provider();
  await provider.loadUsers();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomePage(),
      ),
    ),
  );
}
