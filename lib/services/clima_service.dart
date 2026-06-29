import 'dart:convert';
import 'package:http/http.dart' as http;

class ClimaService {
  String removerAcentos(String texto) {
    return texto
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('â', 'a')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ç', 'c');
  }

  Future<Map<String, dynamic>> buscarCidade(
    String cidade,
    String estado,
  ) async {
    final url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=${Uri.encodeComponent(cidade)}'
      '&count=20'
      '&language=pt'
      '&format=json',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final dados = jsonDecode(response.body);

      if (dados['results'] == null || dados['results'].isEmpty) {
        throw Exception('Cidade não encontrada');
      }

      final resultados = dados['results'] as List;

      final estadoDigitado = removerAcentos(estado);

      final cidadeFiltrada = resultados.firstWhere(
        (item) {
          final pais = removerAcentos(item['country']?.toString() ?? '');
          final admin1 = removerAcentos(item['admin1']?.toString() ?? '');

          return pais == 'brasil' && admin1.contains(estadoDigitado);
        },
        orElse: () => throw Exception('Cidade não encontrada nesse estado'),
      );

      return cidadeFiltrada;
    } else {
      throw Exception('Erro ao buscar cidade');
    }
  }

  Future<Map<String, dynamic>> buscarClima(
    double latitude,
    double longitude,
  ) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&current=temperature_2m,relative_humidity_2m,wind_speed_10m'
      '&daily=temperature_2m_max,temperature_2m_min'
      '&timezone=auto',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erro ao buscar clima');
    }
  }
}