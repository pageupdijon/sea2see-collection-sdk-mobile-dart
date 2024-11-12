library sea2see_collection_core;

abstract class Sea2seeCollectionCorePlatform {
  /// Connects to the RFID reader with the specified connection type.
  ///
  /// Returns true if connection is successful, false otherwise.
  Future<bool?> connect(String connectionType);

  /// Disconnects from the RFID reader.
  ///
  /// Returns true if disconnection is successful, false otherwise.
  Future<bool?> disconnect();

  /// Starts the RFID inventory process.
  ///
  /// Returns true if inventory started successfully, false otherwise.
  Future<bool?> startInventory();

  /// Stops the RFID inventory process.
  ///
  /// Returns true if inventory stopped successfully, false otherwise.
  Future<bool?> stopInventory();

  /// Configures the RFID reader power level.
  ///
  /// [power] The power level to set (typically 0-100).
  /// Returns true if power was configured successfully, false otherwise.
  Future<bool?> configurePower(int power);

  /// Stream of RFID tag readings.
  ///
  /// Each event in the stream is a tag ID string.
  Stream<String> get epcStream;
}
