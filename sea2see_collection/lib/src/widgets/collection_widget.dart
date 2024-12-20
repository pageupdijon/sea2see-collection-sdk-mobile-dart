import 'package:flutter/material.dart';
import 'package:sea2see_collection/lib.dart';
import 'package:sea2see_collection/src/widgets/scan_widget.dart';

class CollectionWidget extends StatelessWidget {
  const CollectionWidget({
    required this.child,
    required this.callback,
    this.color,
  });

  final Function(
    Sea2seeCollectionClient client,
    String stream,
  ) callback;
  final Widget? child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Sea2seeCollectionClient client = Sea2seeCollectionClient();
    client.barcodeStream.listen(
      (stream) {
        callback(client, stream);
      },
    );
    return Container(
      child: client.currentQrType == QrTypeEnum.zebra
          ? child
          : ScanWidget(color ?? Colors.white),
    );
  }
}
