import '../models/clima_model.dart';
import '../services/clima_service.dart';
import '../services/banco_service.dart';

class ClimaRepository {
  final ClimaService climaService = ClimaService();
  final BancoService bancoService = BancoService();

  Future<ClimaModel> buscarClimaPorCidade(
    String cidade,
    String estado,
  ) async {
    if (cidade.trim().isEmpty || estado.trim().isEmpty) {
      throw Exception('Digite cidade e estado');
    }

    final cidadeEncontrada = await climaService.buscarCidade(cidade, estado);

    final double latitude = cidadeEncontrada['latitude'];
    final double longitude = cidadeEncontrada['longitude'];

    final String nomeCidade =
        '${cidadeEncontrada['name']} - ${cidadeEncontrada['admin1']} - ${cidadeEncontrada['country']}';

    await bancoService.salvarLocalizacao(
      cidadeEncontrada['name'],
      cidadeEncontrada['admin1'],
      latitude,
      longitude,
    );

    final json = await climaService.buscarClima(latitude, longitude);

    return ClimaModel.fromJson(json, nomeCidade);
  }

  Future<ClimaModel?> buscarUltimaLocalizacaoSalva() async {
    final dados = await bancoService.buscarLocalizacao();

    if (dados.isEmpty) {
      return null;
    }

    final local = dados.first;

    final double latitude = local['latitude'];
    final double longitude = local['longitude'];

    final String nomeCidade =
        '${local['cidade']} - ${local['estado']} - Brasil';

    final json = await climaService.buscarClima(latitude, longitude);

    return ClimaModel.fromJson(json, nomeCidade);
  }
}