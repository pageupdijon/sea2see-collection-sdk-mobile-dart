import 'dart:async';
import 'package:sea2see_collection_core/lib.dart';
import 'package:sea2see_collection_zebra/sea2see_collection_zebra_method_channel.dart';

/// The main class for interacting with the RFID reader.
class Sea2seeCollectionZebra extends Sea2seeCollectionCorePlatform {
  /// Connects to the RFID reader using the specified connection type.
  ///
  /// [connectionType] can be one of:
  /// - 'USB'
  /// - 'BLUETOOTH'
  ///
  /// Returns true if connection is successful, false otherwise.
  ///
  /// Example:
  /// ```dart
  /// final rfid = Sea2seeCollection();
  /// final isConnected = await rfid.connect('USB');
  /// ```
  @override
  Future<bool?> connect(String connectionType) {
    return MethodChannelSea2seeCollectionZebra.instance.connect(connectionType);
  }

  /// Disconnects from the RFID reader.
  ///
  /// Returns true if disconnection is successful, false otherwise.
  ///
  /// Example:
  /// ```dart
  /// final rfid = Sea2seeCollection();
  /// final isDisconnected = await rfid.disconnect();
  /// ```
  @override
  Future<bool?> disconnect() {
    return MethodChannelSea2seeCollectionZebra.instance.disconnect();
  }

  /// Starts the RFID inventory process.
  ///
  /// Returns true if inventory started successfully, false otherwise.
  /// Tag readings will be available through the [tagStream].
  ///
  /// Example:
  /// ```dart
  /// final rfid = Sea2seeCollection();
  /// final started = await rfid.startInventory();
  /// rfid.tagStream.listen((tag) {
  ///   print('Tag read: $tag');
  /// });
  /// ```
  @override
  Future<bool?> startInventory() {
    return MethodChannelSea2seeCollectionZebra.instance.startInventory();
  }

  /// Stops the RFID inventory process.
  ///
  /// Returns true if inventory stopped successfully, false otherwise.
  ///
  /// Example:
  /// ```dart
  /// final rfid = Sea2seeCollection();
  /// final stopped = await rfid.stopInventory();
  /// ```
  @override
  Future<bool?> stopInventory() {
    return MethodChannelSea2seeCollectionZebra.instance.stopInventory();
  }

  /// Configures the RFID reader power level.
  ///
  /// [power] The power level to set (typically 0-100).
  /// Returns true if power was configured successfully, false otherwise.
  ///
  /// Example:
  /// ```dart
  /// final rfid = Sea2seeCollection();
  /// final configured = await rfid.configurePower(30);
  /// ```
  @override
  Future<bool?> configurePower(int power) {
    return MethodChannelSea2seeCollectionZebra.instance.configurePower(power);
  }

  /// Stream of RFID tag readings.
  ///
  /// Each event in the stream is a tag ID string.
  /// Subscribe to this stream to receive tag readings when inventory is running.
  ///
  /// Example:
  /// ```dart
  /// final rfid = Sea2seeCollection();
  /// rfid.tagStream.listen((tag) {
  ///   print('Tag read: $tag');
  /// });
  /// ```
  @override
  Stream<String> get epcStream =>
      MethodChannelSea2seeCollectionZebra.instance.epcStream;
}
