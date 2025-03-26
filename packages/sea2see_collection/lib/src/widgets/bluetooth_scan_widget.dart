import 'package:flutter/material.dart';
import 'package:sea2see_collection_bbox/widgets/bluetooth_widget.dart';


class BluetoothScanWidget extends StatelessWidget {
  const BluetoothScanWidget({Key? key, required this.onPressed}) : super(key: key);

  final void Function({required String macAddress, required String name}) onPressed;

  @override
  Widget build(BuildContext context) {
    return BluetoothWidget(onPressed: onPressed);
  }
}