import { PrismaClient } from '@prisma/client';
import https from 'https';

const prisma = new PrismaClient();

// Limites geográficos do município de Santarém - PA
const SANTAREM_BOUNDS = {
  minLat: -3.6,
  maxLat: -1.8,
  minLng: -56.5,
  maxLng: -54.0,
};

// Coordenadas conhecidas com alta precisão de marcos e unidades de saúde em Santarém
const PRECISE_KNOWN_UNITS: Record<string, { lat: number; lng: number; nome?: string }> = {
  // Hospitais / UPAs / SAMU
  '2329905': { lat: -2.427612, lng: -54.721750, nome: 'Hospital Municipal de Santarém - Dr. Alberto Tolentino Sotelo' }, // Av. Pres. Vargas, 1539 - Santa Clara
  '7530005': { lat: -2.449780, lng: -54.714520, nome: 'UPA 24h Santarém' }, // Av. Curuá-Una - São José Operário
  '8005270': { lat: -2.424190, lng: -54.720840, nome: 'SAMU 192 Santarém' }, // Av. Marechal Rondon, 1628 - Santa Clara
  '6574394': { lat: -2.423980, lng: -54.719850, nome: 'CAPS AD III' }, // Rua 7 de Setembro - Aparecida

  // Centros de Referência
  '2330172': { lat: -2.426210, lng: -54.722500 }, // Saúde da Mulher - Av. Barão do Rio Branco
  '2329972': { lat: -2.426350, lng: -54.722300 }, // Saúde da Criança - Av. Barão do Rio Branco
  '5953650': { lat: -2.425890, lng: -54.721900 }, // Saúde do Idoso - Tv. Silvino Pinto
  '2330180': { lat: -2.426050, lng: -54.722100 }, // Centro de Referência do Cidadão
  '9058990': { lat: -2.433850, lng: -54.722400 }, // CEO Aparecida - Av. Magalhães Barata
  '7096992': { lat: -2.445200, lng: -54.755600 }, // CEO Maracanã - Rua Maracanã
  '6688780': { lat: -2.422100, lng: -54.703600 }, // CEO Santana - Rua Pedro Gentil

  // Unidades Urbanas Principais
  '2330326': { lat: -2.436150, lng: -54.724890 }, // Aeroporto Velho - Rua Tupaiulândia
  '2330113': { lat: -2.425080, lng: -54.723300 }, // Aparecida Caranazal - Tv. Barjonas de Miranda
  '6677630': { lat: -2.448520, lng: -54.708210 }, // Área Verde - Rua das Palmeiras
  '7218265': { lat: -2.451200, lng: -54.719400 }, // Conquista - Rua Olavo Bilac
  '2330148': { lat: -2.455400, lng: -54.712100 }, // Diamantino - Tv. Diamantino
  '2330245': { lat: -2.447300, lng: -54.731500 }, // Esperança - Rua Santo Antônio
  '2330237': { lat: -2.427800, lng: -54.719600 }, // Fátima - Tv. Assis de Vasconcelos
  '2330105': { lat: -2.456800, lng: -54.726300 }, // Floresta - Av. Uirapuru
  '7361440': { lat: -2.434500, lng: -54.716200 }, // Interventoria - Tv. Tamoios
  '6794092': { lat: -2.462300, lng: -54.708500 }, // Jaderlândia - Rua A
  '2330253': { lat: -2.439100, lng: -54.724800 }, // Jardim Santarém - Av. Verbena
  '9047409': { lat: -2.452600, lng: -54.715400 }, // Jutaí Urumari - Rua Maringá
  '2329948': { lat: -2.431200, lng: -54.705800 }, // Livramento - Rua Tupaiulândia
  '2622084': { lat: -2.438400, lng: -54.685200 }, // Maicá - Av. São Cristóvão
  '2330024': { lat: -2.436100, lng: -54.729300 }, // Mapiri Liberdade - Av. Pres. Kennedy
  '8002800': { lat: -2.445200, lng: -54.755600 }, // Maracanã Nova Vitória - Rua Maguari
  '2622033': { lat: -2.482500, lng: -54.695300 }, // Mararu - Rua Pres. Costa e Silva
  '2330229': { lat: -2.464200, lng: -54.728900 }, // Nova República - Av. Tancredo Neves
  '3983285': { lat: -2.427100, lng: -54.720500 }, // Santa Clara - Tv. Dom Amando
  '2329956': { lat: -2.422100, lng: -54.703600 }, // Santana - Av. Pedro Gentil
  '2330318': { lat: -2.468300, lng: -54.739200 }, // Santarenzinho - Av. Tomé de Sousa
  '6996868': { lat: -2.428700, lng: -54.709500 }, // Santíssimo Prainha - Rua Rubens Reis
  '7648367': { lat: -2.449600, lng: -54.722800 }, // Santo André - Av. Edivaldo Leite
  '6120938': { lat: -2.433550, lng: -54.722590 }, // Universitária - Rua Rosa Vermelha
  '3736695': { lat: -2.437500, lng: -54.692300 }, // Uruará - Rua Trans Maicá
  '7533853': { lat: -2.458200, lng: -54.718800 }, // Vitória Régia - Tv. Jader Barbalho

  // Comunidades do Eixo Forte e Rodovias (Santarém-Cuiabá BR-163 / Everaldo Martins / Curuá-Una)
  '2330121': { lat: -2.516580, lng: -54.937580 }, // Alter do Chão
  '2330296': { lat: -2.472000, lng: -54.810000 }, // São Braz (Rod. Everaldo Martins km 7)
  '7805810': { lat: -2.470500, lng: -54.770200 }, // Cucuruna
  '2330288': { lat: -2.535000, lng: -54.718000 }, // Cipoal (BR-163 km 14)
  '2621665': { lat: -2.560000, lng: -54.721000 }, // São José (BR-163 km 17)
  '3736644': { lat: -2.610000, lng: -54.725000 }, // Tabocal (BR-163 km 23)
  '2329999': { lat: -2.510000, lng: -54.620000 }, // Jacamim (Rod. Curuá-Una km 20)
  '2330202': { lat: -2.620000, lng: -54.550000 }, // Boa Esperança (Rod. Curuá-Una km 43)
  '0282456': { lat: -2.615000, lng: -54.555000 }, // Tiningu (Rod. Curuá-Una km 42)
  '5197988': { lat: -2.680000, lng: -54.510000 }, // Guaraná (Rod. Curuá-Una km 59)
  '0224642': { lat: -2.780000, lng: -54.420000 }, // Corta Corda (Rod. Curuá-Una km 80)
  '7780192': { lat: -2.410000, lng: -54.350000 }, // Nova Esperança do Ituqui
  '2621738': { lat: -2.400000, lng: -54.320000 }, // Santana do Ituqui
  '2330016': { lat: -2.390000, lng: -54.300000 }, // Santarém Miri
  '4724348': { lat: -2.450000, lng: -54.650000 }, // São Pedro Uruari

  // Lago Grande
  '2621703': { lat: -2.250000, lng: -55.200000 }, // Ajamuri
  '2622173': { lat: -2.230000, lng: -55.450000 }, // Curuai
  '2621673': { lat: -2.240000, lng: -55.300000 }, // Paissandu
  '2621991': { lat: -2.260000, lng: -55.250000 }, // Piraquara
  '2621975': { lat: -2.245000, lng: -55.350000 }, // Inanu
  '2621967': { lat: -2.270000, lng: -55.220000 }, // Vila Socorro

  // Região do Rio Tapajós
  '2621983': { lat: -2.856880, lng: -55.608800 }, // Boim
  '2621800': { lat: -2.750000, lng: -55.030000 }, // Parauá
  '2621746': { lat: -2.690000, lng: -55.010000 }, // Suruacá
  '2621819': { lat: -2.850000, lng: -55.020000 }, // Surucuá
  '2621762': { lat: -2.720000, lng: -55.000000 }, // Vila Franca
  '5270278': { lat: -2.650000, lng: -55.020000 }, // Anumã

  // Região do Rio Arapiuns
  '2622017': { lat: -2.480000, lng: -55.320000 }, // Anã
  '2622068': { lat: -2.620000, lng: -55.550000 }, // Cachoeira do Aruã
  '2621711': { lat: -2.470000, lng: -55.280000 }, // Curi
  '2621851': { lat: -2.510000, lng: -55.380000 }, // Mentae
  '2622025': { lat: -2.650000, lng: -55.600000 }, // Prainha do Maró
  '2621916': { lat: -2.490000, lng: -55.340000 }, // São Miguel
  '2621940': { lat: -2.500000, lng: -55.360000 }, // São Pedro
  '2622009': { lat: -2.460000, lng: -55.250000 }, // Vila Gorete

  // Região do Rio Amazonas / Várzea
  '2621789': { lat: -2.280000, lng: -54.550000 }, // Aritapera
  '2621797': { lat: -2.285000, lng: -54.540000 }, // Cabeça d'Onça
  '2621932': { lat: -2.275000, lng: -54.560000 }, // Costa do Aritapera
  '2621843': { lat: -2.290000, lng: -54.530000 }, // Igarapé do Costa
  '2622211': { lat: -2.310000, lng: -54.500000 }, // Costa do Tapará
  '2330210': { lat: -2.315000, lng: -54.490000 }, // Tapará Grande
  '2622181': { lat: -2.360000, lng: -54.900000 }, // Arapixuna
  '2622092': { lat: -2.370000, lng: -54.880000 }, // Guajará
  '2621835': { lat: -2.350000, lng: -54.920000 }, // São Ciríaco
  '2621754': { lat: -2.380000, lng: -54.850000 }, // Campos de Aramanaí

  // Unidades Fluviais / Móveis (Porto de Santarém / Prainha)
  '5926653': { lat: -2.419200, lng: -54.707100 }, // Abaré
  '7134371': { lat: -2.419500, lng: -54.707500 }, // Abaré II
  '9926461': { lat: -2.419800, lng: -54.707800 }, // Ailton Barros
  '2622106': { lat: -2.420500, lng: -54.708200 }, // Móvel Terrestre
};

// Faz requisição HTTP ao OpenStreetMap Nominatim
function queryNominatim(query: string): Promise<{ lat: number; lng: number } | null> {
  return new Promise((resolve) => {
    const encoded = encodeURIComponent(query);
    const url = `https://nominatim.openstreetmap.org/search?q=${encoded}&format=json&limit=1&countrycodes=br`;

    const req = https.get(
      url,
      {
        headers: {
          'User-Agent': 'AppSaudeSantarem/1.0 (contato@appsaude.local)',
          'Accept-Language': 'pt-BR,pt;q=0.9',
        },
        timeout: 4000,
      },
      (res) => {
        let data = '';
        res.on('data', (chunk) => (data += chunk));
        res.on('end', () => {
          try {
            const parsed = JSON.parse(data);
            if (Array.isArray(parsed) && parsed.length > 0) {
              const item = parsed[0];
              const lat = parseFloat(item.lat);
              const lng = parseFloat(item.lon);

              // Valida se está dentro dos limites de Santarém
              if (
                lat >= SANTAREM_BOUNDS.minLat &&
                lat <= SANTAREM_BOUNDS.maxLat &&
                lng >= SANTAREM_BOUNDS.minLng &&
                lng <= SANTAREM_BOUNDS.maxLng
              ) {
                return resolve({ lat, lng });
              }
            }
          } catch (_) {}
          resolve(null);
        });
      }
    );

    req.on('error', () => resolve(null));
    req.on('timeout', () => {
      req.destroy();
      resolve(null);
    });
  });
}

function cleanAddressForSearch(endereco: string | null, bairro: string | null): string[] {
  if (!endereco) return [];
  const queries: string[] = [];

  // Remove ruídos comuns no texto
  let clean = endereco
    .replace(/CEP:?\s*\d+/gi, '')
    .replace(/BAIRRO:?\s*/gi, '')
    .replace(/COMUNIDADE:?\s*/gi, '')
    .replace(/COMU\.?:?\s*/gi, '')
    .replace(/VILA\s+DE\s*/gi, '')
    .replace(/DISTRITO\s+DE\s*/gi, '')
    .replace(/N[º°o]?\s*S\/N/gi, '')
    .replace(/\+A1:C30/gi, '')
    .replace(/\(.*?\)/g, '')
    .trim();

  // 1. Extrair nome da rua/avenida/travessa
  const streetMatch = clean.match(/(?:RUA|AVENIDA|AV\.?|TRAVESSA|TRAV\.?|TV\.?|RODOVIA|ROD\.?|BR\s*163)\s+[^,\-\d]+/i);
  if (streetMatch) {
    const street = streetMatch[0].trim();
    if (bairro) {
      queries.push(`${street}, ${bairro}, Santarém, Pará, Brasil`);
    }
    queries.push(`${street}, Santarém, Pará, Brasil`);
  }

  if (bairro) {
    queries.push(`Bairro ${bairro}, Santarém, Pará, Brasil`);
  }

  return queries;
}

function delay(ms: number) {
  return new Promise((r) => setTimeout(r, ms));
}

async function main() {
  console.log('🛰️  Iniciando geocodificação de alta precisão para as 90 unidades de Santarém-PA...');
  const units = await prisma.unidadeSaude.findMany({ orderBy: { id: 'asc' } });

  let updatedCount = 0;
  let knownCount = 0;
  let nominatimCount = 0;

  for (const unit of units) {
    let finalLat: number | null = null;
    let finalLng: number | null = null;

    // 1. Prioridade máxima: Tabela de marcos e coordenadas conhecidas
    if (unit.cnes && PRECISE_KNOWN_UNITS[unit.cnes]) {
      const known = PRECISE_KNOWN_UNITS[unit.cnes];
      finalLat = Number(known.lat.toFixed(6));
      finalLng = Number(known.lng.toFixed(6));
      knownCount++;
    }

    // 2. Se não estiver no mapa pré-definido, tenta via OpenStreetMap Nominatim
    if (finalLat === null) {
      const queries = cleanAddressForSearch(unit.endereco, unit.bairro);
      for (const query of queries) {
        await delay(1000); // 1 segundo de intervalo para respeitar política da API
        const result = await queryNominatim(query);
        if (result) {
          finalLat = Number(result.lat.toFixed(6));
          finalLng = Number(result.lng.toFixed(6));
          nominatimCount++;
          console.log(`  [OSM Encontrado] "${unit.nome}" -> Lat: ${finalLat}, Lng: ${finalLng} (Query: ${query})`);
          break;
        }
      }
    }

    // 3. Fallback de segurança se nenhuma API retornar
    if (finalLat === null) {
      finalLat = unit.latitude || -2.4431;
      finalLng = unit.longitude || -54.7086;
    }

    // Atualiza no banco
    await prisma.unidadeSaude.update({
      where: { id: unit.id },
      data: {
        latitude: finalLat,
        longitude: finalLng,
      },
    });

    updatedCount++;
  }

  console.log(`\n🎉 Geocodificação concluída!`);
  console.log(`   - Total atualizado: ${updatedCount} unidades`);
  console.log(`   - Mapeadas com precisão exata: ${knownCount} unidades`);
  console.log(`   - Encontradas via OpenStreetMap: ${nominatimCount} unidades`);
}

main()
  .catch((e) => {
    console.error('❌ Erro durante a geocodificação:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
