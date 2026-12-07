# Explora+ — Descubra eventos e planeje viagens

Aplicativo mobile desenvolvido com Flutter para explorar eventos, consultar locais no mapa e organizar experiências. O projeto reúne navegação, localização, favoritos, preferências visuais e integração com uma API HTTP.

## Objetivo

Construir uma experiência mobile que ajude o usuário a descobrir eventos e planejar passeios, praticando arquitetura em camadas, consumo de APIs, geolocalização, mapas e persistência local.

## Funcionalidades e módulos

- Navegação entre as áreas principais do aplicativo.
- Consulta de eventos por meio de uma API.
- Exibição de eventos e locais em mapa com `flutter_map`.
- Acesso à localização do dispositivo com `geolocator`.
- Gerenciamento de favoritos com persistência local.
- Preferência de tema claro e escuro, incluindo configuração do sistema.
- Serviços separados para autenticação, eventos, localização, favoritos e tema.
- Dados demonstrativos de eventos quando a API não responde, conforme o contrato documentado.

## Tecnologias

- Flutter e Dart
- Material 3 e internacionalização pt-BR
- `http` para requisições HTTP
- `flutter_map` e `latlong2` para mapas
- `geolocator` para localização
- `shared_preferences` para preferências e dados locais

## Organização principal

```text
lib/
├── core/          # Serviços compartilhados e tema
├── screens/       # Telas e estrutura principal de navegação
├── services/      # API, autenticação, eventos, favoritos e localização
└── main.dart      # Inicialização e injeção dos serviços
docs/
├── API_CONTRATO.md
└── RODAR_NO_ANDROID_STUDIO.md
```

A estrutura completa pode evoluir conforme os módulos forem desenvolvidos. Consulte as pastas de `lib/` para ver a implementação atual.

## Requisitos

- Flutter SDK compatível com a versão definida no `pubspec.yaml`
- Dart SDK compatível
- Android Studio ou VS Code com ferramentas Flutter
- Acesso à internet para consultar a API e carregar mapas
- Permissão de localização para recursos que dependem da posição do dispositivo

## Instalação e execução

Clone o repositório e instale as dependências:

```bash
git clone https://github.com/Moisasb/explora_app.git
cd explora_app
flutter pub get
flutter run
```

Para apontar o aplicativo a outro endereço de API:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Use `localhost` no desktop, `10.0.2.2` no emulador Android para acessar o computador host, ou o IP local do computador em um celular físico.

## Contrato da API

O contrato de referência está em [docs/API_CONTRATO.md](docs/API_CONTRATO.md). Ele descreve os formatos esperados para eventos e autenticação, incluindo:

- `GET /eventos`
- `POST /auth/register`
- `POST /auth/login`
- `GET /auth/me`

**Importante:** o contrato documenta a integração esperada pelo aplicativo; ele não significa que um servidor back-end esteja incluído neste repositório. É necessário executar uma API compatível para utilizar os recursos remotos. Em caso de indisponibilidade, o app prevê eventos demonstrativos.

## Documentação adicional

- [Como executar no Android Studio](docs/RODAR_NO_ANDROID_STUDIO.md)
- [Contrato da API](docs/API_CONTRATO.md)

## Aprendizados

O projeto permite praticar consumo de API REST, programação assíncrona, organização de serviços, geolocalização, mapas, persistência local e construção de interfaces Flutter.

## Repositório

[github.com/Moisasb/explora_app](https://github.com/Moisasb/explora_app)
