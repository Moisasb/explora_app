import 'package:geolocator/geolocator.dart';

import 'localizacao_service.dart';

class ProvedorGeolocator implements ProvedorLocalizacao {
  const ProvedorGeolocator();

  PermissaoLocal _converter(LocationPermission permissao) {
    switch (permissao) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return PermissaoLocal.concedida;
      case LocationPermission.deniedForever:
        return PermissaoLocal.bloqueada;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return PermissaoLocal.negada;
    }
  }

  @override
  Future<bool> servicoAtivo() => Geolocator.isLocationServiceEnabled();

  @override
  Future<PermissaoLocal> permissao() async {
    return _converter(await Geolocator.checkPermission());
  }

  @override
  Future<PermissaoLocal> pedirPermissao() async {
    return _converter(await Geolocator.requestPermission());
  }

  @override
  Future<PosicaoLocal> posicaoAtual() async {
    final posicao = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return PosicaoLocal(posicao.latitude, posicao.longitude);
  }

  @override
  Future<void> abrirConfiguracoesApp() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<void> abrirConfiguracoesLocalizacao() async {
    await Geolocator.openLocationSettings();
  }
}
