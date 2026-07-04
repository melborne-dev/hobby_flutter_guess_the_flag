class Country {
  const Country({
    required this.name,
    required this.isoCode,
    required this.continent,
    required this.flagCode,
  });

  final String name;
  final String isoCode;
  final String continent;
  final String flagCode;

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      name: json['name'] as String,
      isoCode: json['isoCode'] as String,
      continent: json['continent'] as String,
      flagCode: json['flagCode'] as String,
    );
  }
}
