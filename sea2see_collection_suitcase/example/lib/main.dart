import 'package:flutter/material.dart';
import 'dart:async';

import 'package:sea2see_collection_suitcase/sea2see_collection_suitcase.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _sea2seeCollectionSuitcasePlugin = Sea2seeCollectionSuitcase();
  String _platformVersion = 'Unknown';
  String _connectionStatus = 'Disconnected';
  String _inventoryStatus = 'Stopped';
  List<String> _epcTags = [];
  StreamSubscription<String>? _epcSubscription;

  @override
  void initState() {
    super.initState();

    _epcSubscription = _sea2seeCollectionSuitcasePlugin.epcStream.listen((tag) {
      setState(() {
        _epcTags.add(tag);
      });
    });
  }

  Future<void> configurePower() async {
    bool? success = await _sea2seeCollectionSuitcasePlugin.configurePower(20);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(success == true ? 'Power configured' : 'Configuration failed'),
    ));
  }

  Future<void> connect() async {
    await Permission.bluetooth.request();
    await Permission.bluetoothConnect.request();
    bool? success =
        await _sea2seeCollectionSuitcasePlugin.connect("68:27:19:FF:ED:EF");
    setState(() {
      _connectionStatus = success == true ? 'Connected' : 'Failed to connect';
    });

    // if (success == true) {

    // }
  }

  Future<void> disconnect() async {
    bool? success = await _sea2seeCollectionSuitcasePlugin.disconnect();
    setState(() {
      _connectionStatus =
          success == true ? 'Disconnected' : 'Failed to disconnect';
    });
  }

  Future<void> startInventory() async {
    bool? success = await _sea2seeCollectionSuitcasePlugin.startInventory();
    if (success == true) {
      setState(() {
        _inventoryStatus = 'Running';
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Failed to start inventory'),
      ));
    }
  }

  Future<void> stopInventory() async {
    bool? success = await _sea2seeCollectionSuitcasePlugin.stopInventory();
    if (success == true) {
      _epcSubscription?.cancel();
      setState(() {
        _inventoryStatus = 'Stopped';
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Failed to stop inventory'),
      ));
    }
  }

  @override
  void dispose() {
    _epcSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Sea2See Collection Tester'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Platform: $_platformVersion'),
              const SizedBox(height: 8),
              Text('Connection Status: $_connectionStatus'),
              const SizedBox(height: 8),
              Text('Inventory Status: $_inventoryStatus'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: configurePower,
                child: const Text('Configure Power'),
              ),
              ElevatedButton(
                onPressed: connect,
                child: const Text('Connect 68:27:19:FF:ED:EF'),
              ),
              ElevatedButton(
                onPressed: disconnect,
                child: const Text('Disconnect'),
              ),
              ElevatedButton(
                onPressed: startInventory,
                child: const Text('Start Inventory'),
              ),
              ElevatedButton(
                onPressed: stopInventory,
                child: const Text('Stop Inventory'),
              ),
              const SizedBox(height: 16),
              const Text('EPC Tags:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: ListView.builder(
                  itemCount: _epcTags.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(_epcTags[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
