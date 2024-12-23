import 'package:flutter/material.dart';
import 'package:sea2see_collection/lib.dart';

class ScanWidget extends StatelessWidget {
  const ScanWidget(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Sea2seeCollectionClient client = Sea2seeCollectionClient();
    return IconButton(
      icon: Icon(
        Icons.photo_camera,
        color: color,
      ),
      onPressed: () async {
        client.scanQr();
      },
    );
  }
}
