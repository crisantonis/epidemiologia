import 'package:flutter/material.dart';
import 'login_page.dart';
import 'stats_page.dart';
import 'form_page.dart';

void main() {
  runApp(EpidemiologiaApp());
}

class EpidemiologiaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Epidemiología',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/form': (context) => FormPage(),
        '/stats': (context) => StatsPage(),
      },
    );
  }
}