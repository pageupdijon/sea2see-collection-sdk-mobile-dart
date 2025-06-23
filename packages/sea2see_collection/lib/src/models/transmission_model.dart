class TransmissionModel {
  final String poolId;
  final String clientId;
  final String retrieveServerAddress;
  final String publishServerAddress;
  final String channel;
  final String stakeHolderId;
  final String stakeHolderUnit;

  TransmissionModel({
    required this.poolId,
    required this.clientId,
    required this.retrieveServerAddress,
    required this.publishServerAddress,
    required this.channel,
    required this.stakeHolderId,
    required this.stakeHolderUnit,
  });
}
