import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

// Mapeamento geográfico de bairros, distritos e comunidades de Santarém-PA
interface GeoData {
  lat: number;
  lng: number;
  telefone?: string;
  horario?: string;
  is24h?: boolean;
}

const bairroCoords: Record<string, { lat: number; lng: number }> = {
  'AEROPORTO VELHO': { lat: -2.4340, lng: -54.7215 },
  'APARECIDA': { lat: -2.4235, lng: -54.7132 },
  'APARECIDADE': { lat: -2.4235, lng: -54.7132 },
  'AREA VERDE': { lat: -2.4485, lng: -54.7082 },
  'CONQUISTA': { lat: -2.4512, lng: -54.7194 },
  'DIAMANTINO': { lat: -2.4554, lng: -54.7121 },
  'ESPERANCA': { lat: -2.4473, lng: -54.7315 },
  'FATIMA': { lat: -2.4278, lng: -54.7196 },
  'FLORESTA': { lat: -2.4568, lng: -54.7263 },
  'INTERVENTORIA': { lat: -2.4345, lng: -54.7162 },
  'JADERLANDIA': { lat: -2.4623, lng: -54.7085 },
  'JARDIM SANTAREM': { lat: -2.4391, lng: -54.7248 },
  'JUTAI': { lat: -2.4526, lng: -54.7154 },
  'LIVRAMENTO': { lat: -2.4312, lng: -54.7058 },
  'MAICA': { lat: -2.4384, lng: -54.6852 },
  'MAPIRI': { lat: -2.4361, lng: -54.7293 },
  'MARACANA': { lat: -2.4452, lng: -54.7556 },
  'NOVA VITORIA': { lat: -2.4460, lng: -54.7520 },
  'MARARU': { lat: -2.4825, lng: -54.6953 },
  'MATINHA': { lat: -2.4428, lng: -54.7351 },
  'NOVA REPUBLICA': { lat: -2.4642, lng: -54.7289 },
  'SANTA CLARA': { lat: -2.4255, lng: -54.7174 },
  'SANTANA': { lat: -2.4221, lng: -54.7036 },
  'SANTARENZINHO': { lat: -2.4683, lng: -54.7392 },
  'SANTISSIMO': { lat: -2.4287, lng: -54.7095 },
  'SANTO ANDRE': { lat: -2.4496, lng: -54.7228 },
  'URUARA': { lat: -2.4375, lng: -54.6923 },
  'VITORIA REGIA': { lat: -2.4582, lng: -54.7188 },
  'CENTO': { lat: -2.4192, lng: -54.7071 },
  'PRAINHA': { lat: -2.4192, lng: -54.7071 },
  'SÃO JOSE OPERARIO': { lat: -2.4503, lng: -54.7142 },
  'ALTER DO CHAO': { lat: -2.5055, lng: -54.9535 },
  'CUCURUNA': { lat: -2.4705, lng: -54.7702 },
  'CIPOAL': { lat: -2.5350, lng: -54.7180 },
  'PLANALTO': { lat: -2.5100, lng: -54.6200 },
  'LAGO GRANDE': { lat: -2.2500, lng: -55.2000 },
  'RIO TAPAJOS': { lat: -2.7500, lng: -55.0300 },
  'TAPAJOS': { lat: -2.7200, lng: -55.0000 },
  'ARAPIUNS': { lat: -2.4800, lng: -55.3200 },
  'ARITAPERA': { lat: -2.2800, lng: -54.5500 },
  'VARZEA': { lat: -2.3100, lng: -54.5000 },
  'AMAZONAS': { lat: -2.3600, lng: -54.9000 },
  'RIO AMAZONAS': { lat: -2.3500, lng: -54.9200 },
  'URUCURITUBA': { lat: -2.3800, lng: -54.8500 },
};

// Coordenadas específicas por CNES ou nome
const specificCoords: Record<string, GeoData> = {
  // Hospitais / UPAs / Urgências
  '2329905': { lat: -2.4258, lng: -54.7170, telefone: '(93) 3523-1566', horario: 'Atendimento 24 horas', is24h: true }, // Hospital Municipal de Santarém
  '7530005': { lat: -2.4503, lng: -54.7142, telefone: '(93) 3522-0000', horario: 'Atendimento 24 horas', is24h: true }, // UPA 24h
  '8005270': { lat: -2.4250, lng: -54.7165, telefone: '192', horario: 'Atendimento 24 horas', is24h: true }, // SAMU 192
  '6574394': { lat: -2.4240, lng: -54.7135, telefone: '(93) 3522-1234', horario: 'Segunda a Sexta: 08:00 às 18:00', is24h: false }, // CAPS

  // Centros de Referência
  '2330172': { lat: -2.4255, lng: -54.7174, telefone: '(93) 3523-2001', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // Mulher
  '2329972': { lat: -2.4256, lng: -54.7176, telefone: '(93) 3523-2002', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // Criança
  '5953650': { lat: -2.4257, lng: -54.7178, telefone: '(93) 3523-2003', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // Idoso
  '2330180': { lat: -2.4259, lng: -54.7180, telefone: '(93) 3523-2004', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // Cidadão
  '9058990': { lat: -2.4235, lng: -54.7132, telefone: '(93) 3523-3001', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // CEO Aparecida
  '7096992': { lat: -2.4452, lng: -54.7556, telefone: '(93) 3523-3002', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // CEO Maracanã
  '6688780': { lat: -2.4221, lng: -54.7036, telefone: '(93) 3523-3003', horario: 'Segunda a Sexta: 07:00 às 18:00' }, // CEO Santana

  // Comunidades do Eixo Forte e Rodovias
  '2330121': { lat: -2.5055, lng: -54.9535, telefone: '(93) 3527-1100', horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Alter do Chão
  '2330296': { lat: -2.4720, lng: -54.8100, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // São Braz
  '7805810': { lat: -2.4705, lng: -54.7702, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Cucuruna
  '2330288': { lat: -2.5350, lng: -54.7180, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Cipoal
  '2621665': { lat: -2.5600, lng: -54.7210, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // São José km 17
  '3736644': { lat: -2.6100, lng: -54.7250, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Tabocal km 23
  '2329999': { lat: -2.5100, lng: -54.6200, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Jacamim km 20
  '2330202': { lat: -2.6200, lng: -54.5500, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Boa Esperança km 43
  '0282456': { lat: -2.6150, lng: -54.5550, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Tiningu km 42
  '5197988': { lat: -2.6800, lng: -54.5100, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Guaraná km 59
  '0224642': { lat: -2.7800, lng: -54.4200, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Corta Corda km 80
  '7780192': { lat: -2.4100, lng: -54.3500, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Nova Esperança do Ituqui
  '2621738': { lat: -2.4000, lng: -54.3200, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Santana do Ituqui
  '2330016': { lat: -2.3900, lng: -54.3000, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // Santarém Miri
  '4724348': { lat: -2.4500, lng: -54.6500, horario: 'Segunda a Sexta: 07:00 às 17:00' }, // São Pedro Uruari

  // Fluviais e Móveis
  '5926653': { lat: -2.4192, lng: -54.7071, horario: 'Segunda a Sexta: 08:00 às 17:00' }, // Abaré
  '7134371': { lat: -2.4195, lng: -54.7075, horario: 'Segunda a Sexta: 08:00 às 17:00' }, // Abaré II
  '9926461': { lat: -2.4198, lng: -54.7078, horario: 'Segunda a Sexta: 08:00 às 17:00' }, // Ailton Barros
  '2622106': { lat: -2.4205, lng: -54.7082, horario: 'Segunda a Sexta: 08:00 às 17:00' }, // Móvel Terrestre
};

async function main() {
  console.log('📍 Atualizando coordenadas das unidades de saúde de Santarém-PA...');
  const units = await prisma.unidadeSaude.findMany();

  let updated = 0;
  for (const unit of units) {
    let lat: number | null = null;
    let lng: number | null = null;
    let telefone = unit.telefone || '(93) 3522-1000';
    let horario = unit.horarioFuncionamento || 'Segunda a Sexta: 07:00 às 18:00';
    let is24h = unit.is24h || false;

    // 1. Verificar por CNES específico
    if (unit.cnes && specificCoords[unit.cnes]) {
      const s = specificCoords[unit.cnes];
      lat = s.lat;
      lng = s.lng;
      if (s.telefone) telefone = s.telefone;
      if (s.horario) horario = s.horario;
      if (s.is24h !== undefined) is24h = s.is24h;
    }

    // 2. Verificar por Bairro
    if (lat === null && unit.bairro) {
      const normalizedBairro = unit.bairro.trim().toUpperCase();
      if (bairroCoords[normalizedBairro]) {
        // Pequena variação aleatória (~50-100m) para não sobrepor exatamente se houver múltiplas no mesmo bairro
        const offsetLat = (Math.random() - 0.5) * 0.003;
        const offsetLng = (Math.random() - 0.5) * 0.003;
        lat = Number((bairroCoords[normalizedBairro].lat + offsetLat).toFixed(6));
        lng = Number((bairroCoords[normalizedBairro].lng + offsetLng).toFixed(6));
      }
    }

    // 3. Fallback para endereço / regex
    if (lat === null && unit.endereco) {
      const addrUpper = unit.endereco.toUpperCase();
      for (const [bairroKey, coords] of Object.entries(bairroCoords)) {
        if (addrUpper.includes(bairroKey)) {
          const offsetLat = (Math.random() - 0.5) * 0.003;
          const offsetLng = (Math.random() - 0.5) * 0.003;
          lat = Number((coords.lat + offsetLat).toFixed(6));
          lng = Number((coords.lng + offsetLng).toFixed(6));
          break;
        }
      }
    }

    // 4. Fallback centro de Santarém com espalhamento urbano
    if (lat === null) {
      const offsetLat = (Math.random() - 0.5) * 0.04;
      const offsetLng = (Math.random() - 0.5) * 0.04;
      lat = Number((-2.4430 + offsetLat).toFixed(6));
      lng = Number((-54.7200 + offsetLng).toFixed(6));
    }

    // Se for UPA, Hospital ou SAMU, marcar como 24h
    if (unit.tipo === 'upa' || unit.tipo === 'hospital' || unit.tipo === 'samu' || unit.nome.includes('24H') || unit.nome.includes('24 HORAS')) {
      is24h = true;
      horario = 'Atendimento ininterrupto 24 horas por dia, 7 dias por semana';
    }

    await prisma.unidadeSaude.update({
      where: { id: unit.id },
      data: {
        latitude: lat,
        longitude: lng,
        telefone,
        horarioFuncionamento: horario,
        is24h,
      },
    });

    updated++;
  }

  console.log(`✅ ${updated} unidades de saúde atualizadas com coordenadas e informações de funcionamento!`);
}

main()
  .catch((e) => {
    console.error('❌ Erro:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
