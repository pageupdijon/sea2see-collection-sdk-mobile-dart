import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _sea2seeCollectionQrZebraPlugin = Sea2seeCollectionQrZebra();
  String lastTag = 'No tag read';
  List<String> tagHistory = [];

  @override
  void initState() {
    super.initState();
    _sea2seeCollectionQrZebraPlugin.barcodeStream.listen((tag) {
      setState(() {
        lastTag = tag;
        tagHistory.add(tag);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Plugin example app'),
        ),
        body: Center(
          child: Text('Last tag : $lastTag\n'),
        ),
      ),
    );
  }
}
