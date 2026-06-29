class ClimaModel {
  final String cidade;
  final double temperatura;
  final double umidade;
  final double vento;
  final double maxima;
  final double minima;

  ClimaModel({
    required this.cidade,
    required this.temperatura,
    required this.umidade,
    required this.vento,
    required this.maxima,
    required this.minima,
  });

  factory ClimaModel.fromJson(Map<String, dynamic> json, String cidade) {
    return ClimaModel(
      cidade: cidade,
      temperatura: json['current']['temperature_2m'].toDouble(),
      umidade: json['current']['relative_humidity_2m'].toDouble(),
      vento: json['current']['wind_speed_10m'].toDouble(),
      maxima: json['daily']['temperature_2m_max'][0].toDouble(),
      minima: json['daily']['temperature_2m_min'][0].toDouble(),
    );
  }
}