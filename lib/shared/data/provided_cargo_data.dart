const String providedCargoCsv = r'''
carga_id;nome;destino;categoria;nivel_risco;fragilidade;embalagem;peso_kg;instrucoes;status
CARGA-001;Vidro temperado;São Paulo - SP;Vidros;Alto;Alta;Caixa reforçada com separadores;420;Manter na vertical e evitar vibração contínua;Em trânsito
CARGA-002;Painéis de vidro laminado;Campinas - SP;Vidros;Alto;Alta;Rack A-frame com proteção;680;Manter apoiado e protegido;Aguardando coleta
CARGA-003;Bobinas de madeira;Santos - SP;Madeira;Médio;Média;Amarração em pallet;950;Proteger contra umidade;Entregue
CARGA-004;Painéis MDF;São José dos Campos - SP;Madeira;Médio;Média;Pallet envolto em filme;720;Evitar contato com água;Em trânsito
CARGA-005;Mobiliário de madeira;Sorocaba - SP;Madeira;Baixo;Média;Caixas de papelão e cantoneiras;310;Evitar empilhamento excessivo;Entregue
CARGA-006;Chapas de aço;Cubatão - SP;Metais;Médio;Baixa;Pallet metálico e cintas;1800;Verificar cintas antes da movimentação;Em trânsito
CARGA-007;Perfis de alumínio;Guarulhos - SP;Metais;Médio;Média;Feixes com proteção de bordas;860;Evitar torção dos feixes;Aguardando coleta
CARGA-008;Peças fundidas;Betim - MG;Metais;Médio;Baixa;Caixas industriais;1250;Distribuir peso uniformemente;Entregue
CARGA-009;Tubos de aço;Rio de Janeiro - RJ;Metais;Médio;Baixa;Berços e cintas;2100;Inspecionar amarrações;Em trânsito
CARGA-010;Componentes eletrônicos;Manaus - AM;Eletrônicos;Alto;Alta;Caixas antiestáticas;190;Evitar umidade e impactos;Em trânsito
CARGA-011;Placas de circuito;Campinas - SP;Eletrônicos;Alto;Alta;Embalagem antiestática acolchoada;85;Manusear com cuidado antiestático;Aguardando coleta
CARGA-012;Servidores de rack;Brasília - DF;Eletrônicos;Alto;Alta;Caixa original com espuma;560;Manter posição indicada;Entregue
CARGA-013;Transformadores;Curitiba - PR;Elétrica;Alto;Média;Base de madeira e proteção;1450;Verificar pontos de içamento;Em trânsito
CARGA-014;Cabos industriais;Belo Horizonte - MG;Elétrica;Baixo;Média;Bobinas e travas;780;Evitar desenrolamento;Entregue
CARGA-015;Motores elétricos;Joinville - SC;Máquinas;Médio;Média;Pallet com proteção;980;Evitar entrada de água;Em trânsito
CARGA-016;Bombas hidráulicas;Piracicaba - SP;Máquinas;Médio;Média;Caixa industrial acolchoada;440;Proteger conexões;Aguardando coleta
CARGA-017;Válvulas industriais;Macaé - RJ;Máquinas;Médio;Baixa;Caixas com divisórias;360;Evitar exposição a poeira;Entregue
CARGA-018;Sensores de precisão;São Paulo - SP;Instrumentação;Alto;Alta;Caixa com espuma técnica;75;Evitar choque e umidade;Em trânsito
CARGA-019;Instrumentos de medição;Londrina - PR;Instrumentação;Alto;Alta;Estojo rígido e caixa externa;120;Manter lacre e proteção;Aguardando coleta
CARGA-020;Cerâmica técnica;Canoas - RS;Cerâmica;Alto;Alta;Caixas com divisórias;530;Evitar quedas e vibração;Em trânsito
CARGA-021;Revestimentos cerâmicos;Ribeirão Preto - SP;Cerâmica;Alto;Alta;Pallet com cantoneiras;900;Não inclinar pallet;Entregue
CARGA-022;Porcelanato;Vitória - ES;Cerâmica;Alto;Alta;Pallet protegido;1100;Evitar impactos nas bordas;Em trânsito
CARGA-023;Louças industriais;São Paulo - SP;Cerâmica;Alto;Alta;Caixas com espuma e separadores;350;Manter caixas na posição correta;Aguardando coleta
CARGA-024;Granito beneficiado;Bauru - SP;Pedras;Médio;Baixa;Cavalete reforçado;2400;Verificar estabilidade do suporte;Em trânsito
CARGA-025;Mármore em placas;Itajaí - SC;Pedras;Médio;Média;Cavalete com proteção;1900;Evitar movimentação lateral;Entregue
CARGA-026;Papel kraft em bobinas;Jundiaí - SP;Papel;Médio;Média;Bobinas envoltas e travadas;1300;Proteger contra umidade;Em trânsito
CARGA-027;Papelão ondulado;Araraquara - SP;Papel;Baixo;Média;Pallet plastificado;620;Manter seco;Entregue
CARGA-028;Plásticos granulados;Paulínia - SP;Plásticos;Baixo;Baixa;Sacos industriais em pallet;1000;Evitar perfuração de sacos;Em trânsito
CARGA-029;Resina plástica não perigosa;Caxias do Sul - RS;Plásticos;Médio;Média;Tambores apropriados para o produto;740;Evitar calor excessivo;Aguardando coleta
CARGA-030;Peças automotivas;Taubaté - SP;Automotivo;Médio;Média;Caixas compartimentadas;890;Evitar peças soltas;Em trânsito
CARGA-031;Radiadores automotivos;São Bernardo do Campo - SP;Automotivo;Médio;Média;Caixas com proteção de cantos;480;Não comprimir embalagens;Entregue
CARGA-032;Pneus industriais;Goiânia - GO;Automotivo;Baixo;Baixa;Empilhados e cintados;1150;Conferir estabilidade;Em trânsito
CARGA-033;Baterias industriais seladas;Salvador - BA;Energia;Alto;Média;Embalagem apropriada e fixa;980;Seguir requisitos de transporte aplicáveis;Aguardando coleta
CARGA-034;Painéis solares;Campo Grande - MS;Energia;Alto;Alta;Caixas com divisórias e pallet;720;Evitar flexão e impactos;Em trânsito
CARGA-035;Turbinas pequenas;Florianópolis - SC;Máquinas;Alto;Média;Base de transporte customizada;1600;Inspecionar fixação;Entregue
CARGA-036;Equipamentos de laboratório;São Paulo - SP;Laboratório;Alto;Alta;Caixa rígida com espuma;280;Evitar choque e inclinação;Em trânsito
CARGA-037;Refrigeradores comerciais;Osasco - SP;Refrigeração;Médio;Média;Caixa original e pallet;650;Manter orientação indicada;Aguardando coleta
CARGA-038;Unidades de ar-condicionado;Niterói - RJ;Refrigeração;Médio;Média;Pallet e proteção externa;840;Evitar tombamento;Entregue
CARGA-039;Alimentos secos embalados;Uberlândia - MG;Alimentos;Baixo;Média;Caixas em pallet;600;Manter limpo e seco;Em trânsito
CARGA-040;Café ensacado;Varginha - MG;Alimentos;Baixo;Média;Sacos em pallet protegido;950;Evitar umidade e odores;Entregue
CARGA-041;Óleo vegetal embalado;Maringá - PR;Alimentos;Médio;Média;Bombonas em pallet;720;Verificar fechamento e contenção;Em trânsito
CARGA-042;Têxteis industriais;Blumenau - SC;Têxtil;Baixo;Média;Fardos envoltos;520;Proteger de água e poeira;Aguardando coleta
CARGA-043;Tecidos técnicos;Americana - SP;Têxtil;Baixo;Média;Rolos embalados;430;Evitar esmagamento;Entregue
CARGA-044;Equipamentos de proteção;Recife - PE;Segurança;Baixo;Média;Caixas em pallet;390;Manter embalagem íntegra;Em trânsito
CARGA-045;Ferramentas industriais;Manaus - AM;Ferramentas;Médio;Baixa;Caixas reforçadas;670;Distribuir carga por pallet;Entregue
CARGA-046;Estruturas metálicas;São José dos Campos - SP;Construção;Médio;Baixa;Feixes com cintas;1750;Conferir pontos de apoio;Em trânsito
CARGA-047;Blocos de concreto;Ponta Grossa - PR;Construção;Médio;Baixa;Pallet e filme stretch;2200;Verificar capacidade do pallet;Aguardando coleta
CARGA-048;Tintas à base de água;São Paulo - SP;Materiais;Médio;Média;Latas em caixas e pallet;560;Proteger contra vazamentos e calor;Em trânsito
CARGA-049;Materiais isolantes;Cuiabá - MT;Construção;Baixo;Média;Fardos comprimidos e embalados;470;Evitar exposição prolongada à umidade;Entregue
CARGA-050;Peças de impressão 3D;Santos - SP;Manufatura;Médio;Alta;Caixa acolchoada;210;Evitar deformação e impacto;Aguardando coleta
CARGA-051;Componentes pneumáticos;Volta Redonda - RJ;Máquinas;Médio;Média;Caixas com divisórias;320;Proteger conexões e vedantes;Em trânsito
''';

List<Map<String, dynamic>> parseProvidedCargoCsv() {
  const fieldCount = 10;
  final lines = providedCargoCsv.trim().split(RegExp(r'\r?\n'));
  if (lines.length < 2) {
    throw const FormatException('O arquivo de cargas não contém registros.');
  }

  return lines.skip(1).map((line) {
    final fields = line.split(';').map((field) => field.trim()).toList();
    if (fields.length != fieldCount) {
      throw FormatException('Registro de carga inválido: $line');
    }

    final weightKg = double.tryParse(fields[7]);
    if (weightKg == null || weightKg < 0) {
      throw FormatException('Peso inválido para a carga ${fields[0]}.');
    }

    return <String, dynamic>{
      'qr_code': fields[0],
      'name': fields[1],
      'destination': fields[2],
      'category': fields[3],
      'risk_level': fields[4],
      'fragility_level': fields[5],
      'package_type': fields[6],
      'weight_kg': weightKg,
      'handling_instructions': fields[8],
      'status': fields[9],
    };
  }).toList(growable: false);
}
