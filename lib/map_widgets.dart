import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'data.dart';
import 'theme.dart';

const String kTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

const String kUserAgent = 'com.example.explora_app';

const ColorFilter _filtroEscuro = ColorFilter.matrix(<double>[
  0.494, -1.230, -0.124, 0, 241,
  -0.366, -0.370, -0.124, 0, 241,
  -0.366, -1.230, 0.736, 0, 241,
  0, 0, 0, 1, 0,
]);

class CamadaTiles extends StatelessWidget {
  const CamadaTiles({super.key});

  @override
  Widget build(BuildContext context) {
    final camada = TileLayer(
      urlTemplate: kTileUrl,
      userAgentPackageName: kUserAgent,
    );
    if (Theme.of(context).brightness != Brightness.dark) return camada;
    return ColorFiltered(colorFilter: _filtroEscuro, child: camada);
  }
}

class RotaMapaPreview extends StatelessWidget {
  const RotaMapaPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final pontos = <LatLng>[for (final a in atividades) a.ponto];
    final escuro = Theme.of(context).brightness == Brightness.dark;

    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: pontos,
          padding: const EdgeInsets.all(28),
          maxZoom: 15,
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
      ),
      children: [
        const CamadaTiles(),
        PolylineLayer(
          polylines: [
            Polyline(
              points: pontos,
              strokeWidth: 4,
              color: escuro ? const Color(0xFF6EA8FF) : kBlue,
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (var i = 0; i < atividades.length; i++)
              Marker(
                point: atividades[i].ponto,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: atividades[i].status == Status.concluido
                        ? kGreen
                        : kBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
