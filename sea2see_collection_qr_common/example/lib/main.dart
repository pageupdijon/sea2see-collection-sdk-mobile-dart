import 'package:flutter/material.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _qrCode = 'Unknown';
  final _sea2seeCollectionQrCommonPlugin = Sea2seeCollectionQrCommon();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Plugin example app'),
        ),
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              final result =
                  await _sea2seeCollectionQrCommonPlugin.scanQrCode();
              setState(() {
                _qrCode = result ?? 'Unknown';
              });
            },
            child: Text(_qrCode),
          ),
        ),
      ),
    );
  }
}
