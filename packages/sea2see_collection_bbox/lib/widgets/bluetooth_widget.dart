import 'package:flutter/material.dart';
import 'package:sea2see_collection_bbox/bluetooth_method_channel.dart';
import 'package:sea2see_collection_bbox/models/bluetooth_device.dart';

class BluetoothWidget extends StatelessWidget {
  const BluetoothWidget({super.key, required this.onPressed});

  final void Function({required String macAddress, required String name}) onPressed;

  @override
  Widget build(BuildContext context) {
    var bluetoothMethodChannel = BluetoothMethodChannel();

    return AlertDialog(
      title: const Text('Select a Bluetooth Device'),
      content: StreamBuilder<Map<String, List<BluetoothDevice>>>(
        stream: bluetoothMethodChannel.getDiscoveredDevices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          } else if (!snapshot.hasData || snapshot.data!['devices']!.isEmpty) {
            return const Text('No devices found');
          } else {
            final devices = snapshot.data!['devices']!;
            return SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final device = devices[index];
                  return ListTile(
                    leading: const Icon(Icons.bluetooth),
                    title: Text(device.name),
                    subtitle: Text(device.address),
                    onTap: () {
                      onPressed(macAddress: device.address, name: device.name);
                    },
                  );
                },
              ),
            );
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
