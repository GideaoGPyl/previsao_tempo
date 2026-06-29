import 'package:geolocator/geolocator.dart';

class LocationService {

  Future<Position> obterLocalizacaoAtual() async {

    bool servicoAtivo = await Geolocator.isLocationServiceEnabled();

    if (!servicoAtivo) {
      throw Exception('GPS desativado');
    }

    LocationPermission permissao =
        await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.deniedForever) {
      throw Exception('Permissão negada');
    }

    return await Geolocator.getCurrentPosition();
  }
}