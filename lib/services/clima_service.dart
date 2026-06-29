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

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar cidade');
    }

    final dados = jsonDecode(response.body);

    if (dados['results'] == null || dados['results'].isEmpty) {
      throw Exception('Cidade não encontrada');
    }

    final resultados = dados['results'] as List;

    final estadoDigitado = removerAcentos(estado);

    final cidadesBrasil = resultados.where((item) {
      final pais = removerAcentos(item['country']?.toString() ?? '');
      return pais == 'brasil' || pais == 'brazil';
    }).toList();

    final cidadeFiltrada = cidadesBrasil.where((item) {
      final admin1 = removerAcentos(item['admin1']?.toString() ?? '');
      final admin2 = removerAcentos(item['admin2']?.toString() ?? '');

      return admin1.contains(estadoDigitado) ||
          admin2.contains(estadoDigitado);
    }).toList();

    if (cidadeFiltrada.isNotEmpty) {
      return cidadeFiltrada.first;
    }

    if (cidadesBrasil.isNotEmpty) {
      return cidadesBrasil.first;
    }

    return resultados.first;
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