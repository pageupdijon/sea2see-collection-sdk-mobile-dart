library sea2see_collection;

import 'package:sea2see_collection/src/models/models.dart';
import 'package:sea2see_collection/src/models/transmission_model.dart';
import 'package:sea2see_collection_bbox/sea2see_collection_bbox.dart';
import 'package:sea2see_collection_core/lib.dart';
import 'package:sea2see_collection_qr_common/sea2see_collection_qr_common.dart';
import 'package:sea2see_collection_qr_core/lib.dart';
import 'package:sea2see_collection_qr_zebra/sea2see_collection_qr_zebra.dart';
import 'package:sea2see_collection_zebra/lib.dart';
import 'package:sea2see_transmission/sea2see_transmission.dart';

base class Sea2seeCollectionClient {
  static final Sea2seeCollectionClient _instance =
      Sea2seeCollectionClient._internal();

  final Sea2seeTransmissionClient _transmissionClient;
  Sea2seeCollectionCorePlatform? _sea2seeRfidCollectionClient;
  Sea2seeCollectionQrCorePlatform? _sea2seeQrCollectionClient;
  QrTypeEnum? _currentQrType;
  RfidTypeEnum? _currentRfidType;
  bool _isRfidReaderConnected = false;

  // Singleton constructor
  factory Sea2seeCollectionClient() {
    return _instance;
  }

  Sea2seeCollectionClient._internal()
    : _transmissionClient = Sea2seeTransmissionClient();

  bool get isRfidEnabled => _sea2seeRfidCollectionClient != null;
  bool get isQrEnabled => _sea2seeQrCollectionClient != null;
  bool get isRfidReaderConnected => _isRfidReaderConnected;
  RfidTypeEnum? get currentRfidType => _currentRfidType;
  QrTypeEnum? get currentQrType => _currentQrType;
  Stream<String> get barcodeStream => _sea2seeQrCollectionClient!.barcodeStream;
  Stream<String> get rfidStream => _sea2seeRfidCollectionClient!.epcStream;

  // Initialize the client with Cognito credentials
  Future<void> initialize({
    required TransmissionModel transmission,
    required QrTypeEnum? qrType,
    required RfidTypeEnum? rfidType,
  }) async {
    assert(
      (qrType != null || rfidType != null),
      "Atleast one of the qrType or rfidType should be provided",
    );
    _transmissionClient.initialize(
      poolId: transmission.poolId,
      clientId: transmission.clientId,
      retrieveServerAddress: transmission.retrieveServerAddress,
      publishServerAddress: transmission.publishServerAddress,
      channel: transmission.channel,
      stakeHolderId: transmission.stakeHolderId,
      stakeHolderUnit: transmission.stakeHolderUnit,
    );
    switch (rfidType) {
      case RfidTypeEnum.uhf:
        _sea2seeRfidCollectionClient = Sea2seeCollectionBbox();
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
    _currentQrType = qrType;
    _currentRfidType = rfidType;
  }

  Future<void> switchTransmission({
    required TransmissionModel transmission,
  }) async {
    _transmissionClient.initialize(
      poolId: transmission.poolId,
      clientId: transmission.clientId,
      retrieveServerAddress: transmission.retrieveServerAddress,
      publishServerAddress: transmission.publishServerAddress,
      channel: transmission.channel,
      stakeHolderId: transmission.stakeHolderId,
      stakeHolderUnit: transmission.stakeHolderUnit,
    );
  }

  bool switchCollectionMode(QrTypeEnum? qrType, RfidTypeEnum? rfidType) {
    assert(
      qrType != null && rfidType != null,
      "Atleast one of the parameters should be not null",
    );
    try {
      switch (rfidType) {
        case RfidTypeEnum.zebra:
          _sea2seeRfidCollectionClient = Sea2seeCollectionZebra();
        case RfidTypeEnum.uhf:
          _sea2seeRfidCollectionClient = Sea2seeCollectionBbox();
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
      _currentQrType = qrType;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> configureRfidPower(int power) async {
    if (_sea2seeRfidCollectionClient == null) {
      throw Exception("RFID Client isn't initialized");
    } else {
      return await _sea2seeRfidCollectionClient!.configurePower(power) ?? false;
    }
  }

  Future<bool> connectRfid(
    RfidConnectionTypeEnum? rfidType, {
    String? macAddress,
  }) async {
    if (_sea2seeRfidCollectionClient == null) {
      throw Exception("RFID Client isn't initialized");
    } else {
      bool isConnectionSuccessful = false;
      if (rfidType != null && rfidType == RfidConnectionTypeEnum.BLUETOOTH) {
        if (macAddress != null) {
          isConnectionSuccessful =
              await _sea2seeRfidCollectionClient!.connect(macAddress) ?? false;
        } else {
          isConnectionSuccessful =
              await _sea2seeRfidCollectionClient!.connect(rfidType.name) ??
              false;
        }
      }
      _isRfidReaderConnected = isConnectionSuccessful;
      return isConnectionSuccessful;
    }
  }

  Future<bool?> scanQr() async {
    if (_sea2seeQrCollectionClient == null) {
      throw Exception("Qr Client isn't initialized");
    }
    return _sea2seeQrCollectionClient!.scanQrCode();
  }

  Future<bool> startRfid() async {
    if (_sea2seeRfidCollectionClient == null) {
      throw Exception("Rfid Client isn't initialized");
    }
    return await _sea2seeRfidCollectionClient!.startInventory() ?? false;
  }

  Future<bool> stopRfid() async {
    if (_sea2seeRfidCollectionClient == null) {
      throw Exception("Rfid Client isn't initialized");
    }
    return await _sea2seeRfidCollectionClient!.stopInventory() ?? false;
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

  Future<DistributionDown> getDistribution(String barcode) async {
    if (_sea2seeQrCollectionClient != null) {
      return await _transmissionClient.getDistributions(barcode);
    } else if (_sea2seeRfidCollectionClient != null) {
      return _getDistributionRfid();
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

  Future<String> postDistributions(List<Distribution> distributions) async {
    return await _transmissionClient.postDistributions(distributions);
  }

  Future<String> postSeaBreamDistributions(List<Distribution> distributions) async {
    return await _transmissionClient.postSeaBreamDistributions(distributions);
  }

  Future<String> postDistribution(Distribution distribution) async {
    return await _transmissionClient.postDistribution(distribution);
  }
  // #endregion

  // #region Packaging

  Future<PackagingDown> getPackaging(String barcode) async {
    if (_sea2seeQrCollectionClient != null) {
      return await _transmissionClient.getPackaging(barcode);
    } else if (_sea2seeRfidCollectionClient != null) {
      return _getPackagingRfid();
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<PackagingDown> _getPackagingRfid() async {
    try {
      _sea2seeRfidCollectionClient?.startInventory();
      final result = await _sea2seeRfidCollectionClient?.epcStream.first;
      if (result == null) {
        throw Exception('No RFID data found');
      }
      _sea2seeRfidCollectionClient?.stopInventory();
      return await _transmissionClient.getPackaging(result);
    } catch (e) {
      throw Exception('No RFID data found');
    }
  }

  Future<String> postPackagings(List<Packaging> packagings) async {
    return await _transmissionClient.postPackagings(packagings);
  }

  Future<String> postPackaging(Packaging packaging) async {
    return await _transmissionClient.postPackaging(packaging);
  }
  // #endregion

  // #region Retail

  Future<RetailDown> getRetail(String barcode) async {
    if (_sea2seeQrCollectionClient != null) {
      return await _transmissionClient.getRetail(barcode);
    } else if (_sea2seeRfidCollectionClient != null) {
      return _getRetailRfid();
    } else {
      throw Exception('No barcode scanner found');
    }
  }

  Future<RetailDown> _getRetailRfid() async {
    try {
      _sea2seeRfidCollectionClient?.startInventory();
      final result = await _sea2seeRfidCollectionClient?.epcStream.first;
      if (result == null) {
        throw Exception('No RFID data found');
      }
      _sea2seeRfidCollectionClient?.stopInventory();
      return await _transmissionClient.getRetail(result);
    } catch (e) {
      throw Exception('No RFID data found');
    }
  }

  Future<String> postRetails(List<Retail> retails) async {
    return await _transmissionClient.postRetails(retails);
  }

  Future<String> postMeagreRetails(List<Retail> retails) async {
    return await _transmissionClient.postMeagreRetails(retails);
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

  Future<List<FinalProduct>> getFinalProducts() async {
    return await _transmissionClient.getFinalProducts();
  }

  Future<List<FishProduct>> getFishProducts() async {
    return await _transmissionClient.getFishProducts();
  }

  Future<List<Vessel>> getVessels() async {
    return await _transmissionClient.getVessels();
  }

  Future<List<PortOfLoading>> getPortsOfLoading() async {
    return await _transmissionClient.getPortsOfLoading();
  }

  Future<List<PortOfDischarge>> getPortsOfDischarge() async {
    return await _transmissionClient.getPortsOfDischarge();
  }

  Future<List<Factory>> getFactories() async {
    return await _transmissionClient.getFactories();
  }

  Future<List<Consignee>> getConsignees() async {
    return await _transmissionClient.getConsignees();
  }

  Future<List<FishingBoat>> getFishingBoats() async {
    return await _transmissionClient.getFishingBoats();
  }

  Future<List<TransportCompany>> getTransportCompanies() async {
    return await _transmissionClient.getTransportCompanies();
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

  Future<String> postPacking(Packing packing) async {
    return await _transmissionClient.postPacking(packing);
  }
  
  Future<String> postFishAcquisition(FishAcquisition fishAcquisition) async {
    return await _transmissionClient.postFishAcquisition(fishAcquisition);
  }

  Future<String> postCanning(Canning canning) async {
    return await _transmissionClient.postCanning(canning);
  }

  Future<String> postPackingList(PackingList packingList) async {
    return await _transmissionClient.postPackingList(packingList);
  }

  Future<String> postTunaShipping(TunaShipping tunaShipping) async {
    return await _transmissionClient.postTunaShipping(tunaShipping);
  }

  Future<String> postSale(Sale sale) async {
    return await _transmissionClient.postSale(sale);
  }
}
