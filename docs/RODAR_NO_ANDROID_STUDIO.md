# Rodar o Explora+ com o Android Studio (Windows / PowerShell)

## 1. Preparação (uma vez só)

No Android Studio:

1. **Plugins** (File > Settings > Plugins): instale **Flutter** (instala o Dart junto) e reinicie.
2. **SDK Manager** (Tools > SDK Manager > aba *SDK Tools*): marque
   *Android SDK Command-line Tools (latest)*, *Android SDK Platform-Tools* e
   *Android Emulator* e clique em Apply.

No PowerShell:

```powershell
flutter doctor --android-licenses     # aceite tudo com "y"
flutter doctor -v                     # confira se Android toolchain e Android Studio estão com [✓]
```

Se o Flutter não achar o Android Studio:

```powershell
flutter config --android-studio-dir "C:\Program Files\Android\Android Studio"
```

## 2. Preparar o projeto

```powershell
cd C:\Users\moises.bscruz\Downloads\explora_app
flutter clean
flutter pub get
flutter analyze
flutter test
```

## 3. Criar e abrir um emulador

Pelo Android Studio: Tools > Device Manager > Create Device (ex.: Pixel 7, imagem
do sistema mais recente) > Finish > botão ▶.

Ou pelo PowerShell:

```powershell
flutter emulators                      # lista os emuladores (copie o ID)
flutter emulators --launch NOME_DO_ID  # abre o emulador
flutter devices                        # confirme que ele aparece (ex.: emulator-5554)
```

## 4. Rodar o app

```powershell
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

- `10.0.2.2` é o "localhost" do seu PC visto de dentro do emulador Android.
- Sem backend, omita o `--dart-define`: o app mostra os eventos de demonstração.
- Durante a execução: `r` = hot reload, `R` = hot restart, `q` = sair.

## 5. Rodar pelo botão ▶ do Android Studio

1. File > Open e escolha a pasta **explora_app** (a que contém o `pubspec.yaml`).
2. Aguarde o "Pub get" terminar.
3. No topo, escolha o emulador no seletor de dispositivos.
4. (Opcional, para a API) Run > Edit Configurations > Flutter > main.dart >
   campo **Additional run args**:
   `--dart-define=API_BASE_URL=http://10.0.2.2:3000`
5. Clique em ▶ Run.

## 6. Celular físico

1. Ative as Opções do desenvolvedor e a **Depuração USB** no aparelho e conecte o cabo.
2. `flutter devices` deve listar o celular (aceite a autorização no aparelho).
3. A API precisa estar acessível pela rede: use o IP do PC, não `localhost`:
   ```powershell
   flutter run -d ID_DO_CELULAR --dart-define=API_BASE_URL=http://IP-DO-SEU-PC:3000
   ```

## Problemas comuns

| Sintoma | Solução |
|---|---|
| Primeira compilação demora vários minutos | Normal: o Gradle baixa dependências. |
| `SDK location not found` | Rode `flutter pub get` (ele recria `android/local.properties`) ou `flutter config --android-sdk "C:\Users\SEU_USUARIO\AppData\Local\Android\sdk"`. |
| `Building with plugins requires symlink support` | Ative o Modo de Desenvolvedor do Windows. |
| Falha de Gradle/Java | `flutter doctor -v` mostra o JDK usado; o JDK do Android Studio (JBR) serve. Depois, `flutter clean` e rode de novo. |
| Emulador não aparece em `flutter devices` | Espere o Android terminar de iniciar; confira com `adb devices`. |
| Mapa em branco | O emulador precisa de internet (os tiles vêm do OpenStreetMap). |

## Localização ("Perto de você")

O app pede a permissão de localização quando você toca em **Permitir**, na seção
"Perto de você" da aba Explorar. Se a permissão já tiver sido concedida, a
posição é obtida ao abrir o app.

| Onde roda | O que fazer |
|---|---|
| Emulador Android | Nos três pontos (`...`) do emulador > **Location** > escolha um ponto no mapa (ou digite latitude/longitude) > **Set Location**. Sem isso, o emulador usa uma posição padrão nos EUA. |
| Celular físico | Ligue o GPS e aceite a permissão. |
| Windows | Ligue em Configurações > Privacidade e segurança > **Localização** (serviço e acesso para apps de área de trabalho). |
| Chrome (web) | Aceite o pedido do navegador. |

Se aparecer "Permissão de localização bloqueada", abra **Configurações** pelo
botão da própria seção e libere a localização para o Explora+.

O nome da cidade (ex.: "São Paulo, SP") vem do serviço Nominatim do
OpenStreetMap; sem internet, o app mostra as coordenadas.

