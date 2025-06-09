import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea2see_collection/lib.dart';

void main() {
  testWidgets('adds one to input values', (tester) async {
    Sea2seeCollectionClient().initialize(
      transmission: TransmissionModel(
        poolId: "poolId",
        clientId: "clientId",
        retrieveServerAddress: "retrieveServerAddress",
        publishServerAddress: "publishServerAddress",
        channel: "channel",
        stakeHolderId: "stakeHolderId",
        stakeHolderUnit: "stakeHolderUnit",
      ),
      qrType: QrTypeEnum.zebra,
      rfidType: RfidTypeEnum.zebra,
    );
    await tester.pumpWidget(
      MaterialApp(
        title: 'Flutter Demo',
        home: Scaffold(
          body: Center(
            child: CollectionWidget(
              child: ElevatedButton(onPressed: () {}, child: Text('Press me')),
              callback: (client, data) {},
            ),
          ),
        ),
      ),
    );
  });
}
