import 'package:flutter/material.dart';
import 'package:sea2see_collection_zebra/sea2see_collection_zebra.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: RFIDTestScreen(),
    );
  }
}

class RFIDTestScreen extends StatefulWidget {
  @override
  State<RFIDTestScreen> createState() => _RFIDTestScreenState();
}

class _RFIDTestScreenState extends State<RFIDTestScreen> {
  final Sea2seeCollectionZebra _rfidPlugin = Sea2seeCollectionZebra();
  bool isConnected = false;
  bool isReading = false;
  String lastTag = 'No tag read';
  List<String> tagHistory = [];

  @override
  void initState() {
    super.initState();
    // Listen to tag readings
    _rfidPlugin.epcStream.listen((tag) {
      setState(() {
        lastTag = tag;
        tagHistory.add(tag);
      });
    });
  }

  Future<void> _connect() async {
    try {
      final result = await _rfidPlugin.connect('BLUETOOTH');
      setState(() {
        isConnected = result ?? false;
      });
    } catch (e) {
      print('Connection error: $e');
    }
  }

  Future<void> _disconnect() async {
    try {
      final result = await _rfidPlugin.disconnect();
      setState(() {
        isConnected = !(result ?? true);
      });
    } catch (e) {
      print('Disconnection error: $e');
    }
  }

  Future<void> _toggleReading() async {
    try {
      if (!isReading) {
        final result = await _rfidPlugin.startInventory();
        setState(() {
          isReading = result ?? false;
        });
      } else {
        final result = await _rfidPlugin.stopInventory();
        setState(() {
          isReading = !(result ?? true);
        });
      }
    } catch (e) {
      print('Inventory error: $e');
    }
  }

  Future<void> _configurePower() async {
    try {
      await _rfidPlugin.configurePower(300); // Example power level
    } catch (e) {
      print('Power configuration error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RFID Reader Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Connection Status: ${isConnected ? "Connected" : "Disconnected"}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isConnected ? _disconnect : _connect,
              child: Text(isConnected ? 'Disconnect' : 'Connect'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: isConnected ? _toggleReading : null,
              child: Text(isReading ? 'Stop Reading' : 'Start Reading'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: isConnected ? _configurePower : null,
              child: const Text('Configure Power (300)'),
            ),
            const SizedBox(height: 16),
            Text(
              'Last Tag Read:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(lastTag),
            const SizedBox(height: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Tag History:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: tagHistory.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(tagHistory[index]),
                          dense: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
