import '../models/evento.dart';

const List<Evento> eventosDemonstrativos = <Evento>[
  Evento(
    id: 'demo-1',
    nome: 'Festival de Música',
    local: 'São Paulo - SP',
    categoria: 'Música',
    data: '15/12/2026',
    horario: '14:00 - 22:00',
    preco: 'R\$ 60,00',
    descricao:
        'Um dia inteiro de apresentações ao vivo com artistas nacionais e '
        'novos talentos, em um ambiente aberto com praça de alimentação.',
    latitude: -23.5874,
    longitude: -46.6576,
    destaque: true,
  ),
  Evento(
    id: 'demo-2',
    nome: 'Festival Gastronômico',
    local: 'São Paulo - SP',
    categoria: 'Gastronomia',
    data: '20/12/2026',
    horario: '11:00 - 20:00',
    preco: 'Grátis',
    descricao:
        'Chefs e cozinheiros da cidade reunidos em barracas com pratos '
        'típicos, degustações e oficinas culinárias.',
    latitude: -23.5505,
    longitude: -46.6333,
    destaque: true,
  ),
  Evento(
    id: 'demo-3',
    nome: 'Show ao Vivo',
    local: 'Campinas - SP',
    categoria: 'Shows',
    data: '22/12/2026',
    horario: '20:00 - 23:30',
    preco: 'R\$ 80,00',
    descricao:
        'Noite de show ao vivo com repertório de sucessos e participações '
        'especiais.',
    latitude: -22.9056,
    longitude: -47.0608,
  ),
];
