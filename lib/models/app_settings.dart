class AppSettings {
  String storeName;
  String codePrefix;
  int ptsPerUnit;
  double ptValue;
  int codeCounter;

  AppSettings({
    this.storeName = 'زاد العائلة',
    this.codePrefix = 'ZAD',
    this.ptsPerUnit = 10,
    this.ptValue = 0.5,
    this.codeCounter = 1,
  });

  Map<String, dynamic> toJson() => {
        'storeName': storeName,
        'codePrefix': codePrefix,
        'ptsPerUnit': ptsPerUnit,
        'ptValue': ptValue,
        'codeCounter': codeCounter,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        storeName: json['storeName'] ?? 'زاد العائلة',
        codePrefix: json['codePrefix'] ?? 'ZAD',
        ptsPerUnit: json['ptsPerUnit'] ?? 10,
        ptValue: (json['ptValue'] as num?)?.toDouble() ?? 0.5,
        codeCounter: json['codeCounter'] ?? 1,
      );

  String generateCode() {
    final num = codeCounter.toString().padLeft(4, '0');
    return '$codePrefix-$num';
  }
}
