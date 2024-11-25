library sea2see_collection;

import 'package:sea2see_collection/src/models/models.dart';
import 'package:sea2see_collection_core/lib.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra.dart';
import 'package:sea2see_collection_zebra/lib.dart';
import 'package:sea2see_transmission/sea2see_transmission.dart';

base class Sea2seeCollectionClient {
  static final Sea2seeCollectionClient _instance =
      Sea2seeCollectionClient._internal();

  final Sea2seeTransmissionClient _transmissionClient;
  Sea2seeCollectionCorePlatform? _sea2seeRfidCollectionClient;
  dynamic _sea2seeQrCollectionClient;

  // Singleton constructor
  factory Sea2seeCollectionClient() {
    return _instance;
  }

  Sea2seeCollectionClient._internal()
      : _transmissionClient = Sea2seeTransmissionClient();

  // Initialize the client with Cognito credentials
  Future<void> initialize({
    required String poolId,
    required String clientId,
    required String retrieveServerAddress,
    required String publishServerAddress,
    required String channel,
    required String stakeHolderId,
    required String stakeHolderUnit,
    required QrTypeEnum? qrType,
    required RfidTypeEnum? rfidType,
  }) async {
    assert((qrType != null || rfidType != null),
        "Atleast one of the qrType or rfidType should be provided");
    _transmissionClient.initialize(
      poolId: poolId,
      clientId: clientId,
      retrieveServerAddress: retrieveServerAddress,
      publishServerAddress: publishServerAddress,
      channel: channel,
      stakeHolderId: stakeHolderId,
      stakeHolderUnit: stakeHolderUnit,
    );
    switch (rfidType) {
      case RfidTypeEnum.zebra:
        _sea2seeRfidCollectionClient = Sea2seeCollectionZebra();
      default:
        _sea2seeRfidCollectionClient = null;
    }
    switch (qrType) {
      case QrTypeEnum.zebra:
        _sea2seeQrCollectionClient = Sea2seeCollectionQrZebra();
      case QrTypeEnum.common:
        _sea2seeQrCollectionClient = Sea2seeCollectionQrCommon();
      default:
        _sea2seeQrCollectionClient = null;
    }
  }

  bool switchCollectionMode(QrTypeEnum? qrType, RfidTypeEnum? rfidType) {
    assert(qrType != null && rfidType != null,
        "Atleast one of the parameters should be not null");
    try {
      switch (rfidType) {
        case RfidTypeEnum.zebra:
          _sea2seeRfidCollectionClient = Sea2seeCollectionZebra();
        default:
          _sea2seeRfidCollectionClient = null;
      }
      switch (qrType) {
        case QrTypeEnum.zebra:
          _sea2seeQrCollectionClient = Sea2seeCollectionQrZebra();
        case QrTypeEnum.common:
          _sea2seeQrCollectionClient = Sea2seeCollectionQrCommon();
        default:
          _sea2seeQrCollectionClient = null;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

// #region Authentication methods
  Future<bool> signIn(String username, String password) async {
    return _transmissionClient.signIn(username, password);
  }

  Future<bool> signOut() async {
    return _transmissionClient.signOut();
  }
// #endregion

// #region Distribution

  Future<DistributionDown> getDistributionWithoutCollection(
      String batch) async {
    try {
      return await _transmissionClient.getDistributions(batch);
    } catch (e) {
      throw Exception('No data found');
    }
  }

  Future<DistributionDown> getDistribution() async {
    if (_sea2seeQrCollectionClient != null) {
      return _getDistributionCode();
    } else if (_sea2seeRfidCollectionClient != null) {
      return _getDistributionRfid();
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<DistributionDown> _getDistributionCode() async {
    if (_sea2seeQrCollectionClient is Sea2seeCollectionQrZebra) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrZebra)
              .barcodeStream
              .first;
      return await _transmissionClient.getDistributions(result);
    } else if (_sea2seeQrCollectionClient is Sea2seeCollectionQrCommon) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrCommon)
              .scanQrCode();
      if (result == null) {
        throw Exception('Scan canceled');
      }
      return await _transmissionClient.getDistributions(result);
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<DistributionDown> _getDistributionRfid() async {
    try {
      _sea2seeRfidCollectionClient?.startInventory();
      final result = await _sea2seeRfidCollectionClient?.epcStream.first;
      if (result == null) {
        throw Exception('No RFID data found');
      }
      _sea2seeRfidCollectionClient?.stopInventory();
      return await _transmissionClient.getDistributions(result);
    } catch (e) {
      throw Exception('No RFID data found');
    }
  }

  Future<String> postDistribution(Distribution distribution) async {
    return await _transmissionClient.postDistribution(distribution);
  }
// #endregion

// #region Packaging
  Future<PackagingDown> getPackagingWithoutCollection(String batch) async {
    try {
      return await _transmissionClient.getPackaging(batch);
    } catch (e) {
      throw Exception('No data found');
    }
  }

  Future<PackagingDown> getPackaging() async {
    if (_sea2seeQrCollectionClient != null) {
      return _getPackagingCode();
    } else if (_sea2seeRfidCollectionClient != null) {
      return _getPackagingRfid();
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<PackagingDown> _getPackagingCode() async {
    if (_sea2seeQrCollectionClient is Sea2seeCollectionQrZebra) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrZebra)
              .barcodeStream
              .first;
      if (result.isEmpty) {
        throw Exception('No barcode data found');
      }
      return await _transmissionClient.getPackaging(result);
    } else if (_sea2seeQrCollectionClient is Sea2seeCollectionQrCommon) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrCommon)
              .scanQrCode();
      if (result == null) {
        throw Exception('Scan canceled');
      }
      return await _transmissionClient.getPackaging(result);
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<PackagingDown> _getPackagingRfid() async {
    if (_sea2seeQrCollectionClient is Sea2seeCollectionQrZebra) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrZebra)
              .barcodeStream
              .first;
      return await _transmissionClient.getPackaging(result);
    } else if (_sea2seeQrCollectionClient is Sea2seeCollectionQrCommon) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrCommon)
              .scanQrCode();
      if (result == null) {
        throw Exception('Scan canceled');
      }
      return await _transmissionClient.getPackaging(result);
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<String> postPackaging(Packaging packaging) async {
    return await _transmissionClient.postPackaging(packaging);
  }
// #endregion

// #region Retail

  Future<RetailDown> getRetailWithoutCollection(String batch) async {
    try {
      return await _transmissionClient.getRetail(batch);
    } catch (e) {
      throw Exception('No data found');
    }
  }

  Future<RetailDown> getRetail() async {
    if (_sea2seeQrCollectionClient != null) {
      return _getRetailCode();
    } else if (_sea2seeRfidCollectionClient != null) {
      return _getRetailRfid();
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<RetailDown> _getRetailCode() async {
    if (_sea2seeQrCollectionClient is Sea2seeCollectionQrZebra) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrZebra)
              .barcodeStream
              .first;
      return await _transmissionClient.getRetail(result);
    } else if (_sea2seeQrCollectionClient is Sea2seeCollectionQrCommon) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrCommon)
              .scanQrCode();
      if (result == null) {
        throw Exception('Scan canceled');
      }
      return await _transmissionClient.getRetail(result);
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<RetailDown> _getRetailRfid() async {
    if (_sea2seeQrCollectionClient is Sea2seeCollectionQrZebra) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrZebra)
              .barcodeStream
              .first;
      return await _transmissionClient.getRetail(result);
    } else if (_sea2seeQrCollectionClient is Sea2seeCollectionQrCommon) {
      final result =
          await (_sea2seeQrCollectionClient as Sea2seeCollectionQrCommon)
              .scanQrCode();

      if (result == null) {
        throw Exception('Scan canceled');
      }
      return await _transmissionClient.getRetail(result);
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<String> postRetail(Retail retail) async {
    return await _transmissionClient.postRetail(retail);
  }
// #endregion

  Future<List<Boat>> getBoats() async {
    return await _transmissionClient.getBoats();
  }

  Future<List<FishingZone>> getFishingZones() async {
    return await _transmissionClient.getFishingZones();
  }

  Future<List<Specie>> getSpecies() async {
    return await _transmissionClient.getSpecies();
  }

  Future<List<Buyer>> getBuyers() async {
    return await _transmissionClient.getBuyers();
  }

  Future<String> postReceiving(Receiving receiving) async {
    return await _transmissionClient.postReceiving(receiving);
  }

  Future<String> postShipping(Shipping shipping) async {
    return await _transmissionClient.postShipping(shipping);
  }

  Future<String> postLanding(Landing landing) async {
    return await _transmissionClient.postLanding(landing);
  }

  Future<String> postFishing(List<Fishing> fishing) async {
    return await _transmissionClient.postFishing(fishing);
  }

  Future<String> postAuction(Auction auction) async {
    return await _transmissionClient.postAuction(auction);
  }
}
