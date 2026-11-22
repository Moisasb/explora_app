import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color kGreen = Color(0xFF0F7A45);
const Color kBlue = Color(0xFF1F5FBF);

const Color kGreenLight = Color(0x240F7A45);
const Color kBlueLight = Color(0x241F5FBF);
const Color kMuted = Color(0xFF7D879E);
const Color kBorder = Color(0x338A93A8);

extension TemaContexto on BuildContext {
  Color get superficie => Theme.of(this).colorScheme.surface;
}

BoxDecoration cardBox(
  BuildContext context, {
  double radius = 14,
  Color border = kBorder,
  double bw = 1,
  Color? color,
}) {
  return BoxDecoration(
    color: color ?? context.superficie,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: border, width: bw),
    boxShadow: const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
    ],
  );
}

InputDecoration campoApp(
  BuildContext context, {
  required String rotulo,
  required IconData icone,
  Widget? sufixo,
  String? ajuda,
}) {
  OutlineInputBorder borda([Color cor = kBorder, double largura = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cor, width: largura),
      );

  const erro = Color(0xFFD32F2F);
  return InputDecoration(
    labelText: rotulo,
    helperText: ajuda,
    prefixIcon: Icon(icone, color: kGreen, size: 20),
    suffixIcon: sufixo,
    filled: true,
    fillColor: context.superficie,
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    border: borda(),
    enabledBorder: borda(),
    focusedBorder: borda(kGreen, 1.6),
    errorBorder: borda(erro),
    focusedErrorBorder: borda(erro, 1.6),
  );
}

SystemUiOverlayStyle estiloBarraStatus(BuildContext context) {
  final escuro = Theme.of(context).brightness == Brightness.dark;
  return (escuro ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
      .copyWith(statusBarColor: Colors.transparent);
}
