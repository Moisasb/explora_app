import 'package:flutter/material.dart';

import 'theme.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.onBack, this.trailing});

  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.superficie,
      padding: EdgeInsets.fromLTRB(
        16,
        10 + MediaQuery.paddingOf(context).top,
        16,
        10,
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.superficie,
                  shape: BoxShape.circle,
                  border: Border.all(color: kBorder),
                ),
                child: const Icon(Icons.arrow_back, size: 20),
              ),
            ),
            const SizedBox(width: 10),
          ],
          const Icon(Icons.explore, color: kGreen, size: 30),
          const SizedBox(width: 6),
          const Text(
            'EXPLORA+',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.titulo, {super.key, this.subtitle, this.trailing});

  final String titulo;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.height,
    required this.width,
    required this.colors,
    required this.icon,
    this.radius,
    this.asset,
    this.child,
  });

  final double height;
  final double width;
  final List<Color> colors;
  final IconData icon;
  final BorderRadius? radius;
  final String? asset;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final menorLado = height < width ? height : width;

    return ClipRRect(
      borderRadius: radius ?? BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        width: width,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Center(
              child: Icon(icon, color: Colors.white70, size: menorLado * 0.4),
            ),
            if (asset != null)
              Image.asset(
                asset!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(
    this.label, {
    super.key,
    this.color = kGreen,
    this.bg,
    this.solid = false,
    this.icon,
  });

  final String label;
  final Color color;
  final Color? bg;
  final bool solid;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fundo = solid ? color : (bg ?? color.withValues(alpha: 0.12));
    final texto = solid ? Colors.white : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: texto),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: texto,
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0).toDouble(),
        minHeight: 8,
        backgroundColor: kGreenLight,
        color: kGreen,
      ),
    );
  }
}

class MarcaExplora extends StatelessWidget {
  const MarcaExplora({super.key, required this.titulo, this.subtitulo});

  final String titulo;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kGreen, Color(0xFF0B6B3A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: kGreen.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.explore, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 14),
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitulo!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: kMuted),
          ),
        ],
      ],
    );
  }
}

class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.icone,
    required this.titulo,
    this.mensagem,
    this.acao,
  });

  final IconData icone;
  final String titulo;
  final String? mensagem;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: kGreenLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icone, color: kGreen, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            if (mensagem != null) ...[
              const SizedBox(height: 4),
              Text(
                mensagem!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
            ],
            if (acao != null) ...[
              const SizedBox(height: 14),
              acao!,
            ],
          ],
        ),
      ),
    );
  }
}

void mostrarEmBreve(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Este recurso estará disponível em breve.')),
    );
}
