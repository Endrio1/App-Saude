import { SYMPTOMS_CATALOG, SymptomItem } from '../data/symptomsKnowledge';
import { healthUnitService, UnitWithDistance } from './healthUnitService';

export interface GuidanceRequest {
  symptomIds: string[];
  durationDays?: number;
  latitude?: number;
  longitude?: number;
  radiusKm?: number;
}

export type CareGuidanceLevel = 'EMERGENCY' | 'URGENCY' | 'BASIC_CARE';

export interface GuidanceResult {
  level: CareGuidanceLevel;
  badge: {
    text: string;
    color: string;
    bgColor: string;
  };
  title: string;
  subtitle: string;
  explanation: string;
  recommendedFacilityType: string;
  emergencyPhoneShortcut: string | null;
  selectedSymptomsSummary: Array<{
    id: string;
    name: string;
    category: string;
    adviceSnippet: string;
    isRedFlag: boolean;
  }>;
  practicalGuidelines: string[];
  whatToBring: string[];
  disclaimer: string;
  recommendedUnits: UnitWithDistance[];
}

// Tipos de unidade mapeados para a nova coluna `tipo` (VARCHAR livre)
const UNIT_TYPES = {
  UBS: 'UBS',
  UPA: 'UPA',
  HOSPITAL: 'HOSPITAL',
  POLICLINICA: 'POLICLINICA',
  CAPS: 'CAPS',
  MATERNIDADE: 'MATERNIDADE',
} as const;

export class GuidanceService {
  /**
   * Retorna o catálogo de sintomas disponíveis para o aplicativo
   */
  getSymptomsCatalog() {
    // Agrupa por categorias para facilitar a navegação no app
    const categoriesMap = new Map<string, SymptomItem[]>();

    for (const item of SYMPTOMS_CATALOG) {
      const list = categoriesMap.get(item.category) || [];
      list.push(item);
      categoriesMap.set(item.category, list);
    }

    const grouped = Array.from(categoriesMap.entries()).map(([category, items]) => ({
      category,
      items,
    }));

    return {
      total: SYMPTOMS_CATALOG.length,
      categories: grouped,
      symptoms: SYMPTOMS_CATALOG,
    };
  }

  /**
   * Processa os sintomas selecionados de forma puramente funcional (em memória, sem gravar nada)
   */
  async evaluateOrientation(request: GuidanceRequest): Promise<GuidanceResult> {
    const { symptomIds, latitude, longitude, radiusKm = 25 } = request;

    // Localiza os sintomas informados no catálogo
    const matchedSymptoms = SYMPTOMS_CATALOG.filter((s) => symptomIds.includes(s.id));

    // Se nenhum sintoma reconhecido foi enviado
    if (matchedSymptoms.length === 0) {
      return this.buildDefaultGuidance(latitude, longitude, radiusKm);
    }

    const hasRedFlag = matchedSymptoms.some((s) => s.isRedFlag);
    const hasEmergency = matchedSymptoms.some((s) => s.severity === 'EMERGENCY');
    const hasUrgent = matchedSymptoms.some((s) => s.severity === 'URGENT');

    let level: CareGuidanceLevel;
    let targetUnitTypes: string[];
    let title: string;
    let subtitle: string;
    let explanation: string;
    let recommendedFacilityType: string;
    let emergencyPhoneShortcut: string | null = null;
    let badge = { text: '', color: '', bgColor: '' };
    let guidelines: string[] = [];

    if (hasRedFlag || hasEmergency) {
      level = 'EMERGENCY';
      badge = {
        text: 'EMERGÊNCIA MÉDICA',
        color: '#FFFFFF',
        bgColor: '#D32F2F', // Vermelho
      };
      title = 'Atendimento Imediato Necessário';
      subtitle = 'Sinais de alarme grave detectados';
      recommendedFacilityType = 'Hospital Geral / Pronto-Socorro ou SAMU 192';
      emergencyPhoneShortcut = '192';
      explanation =
        'Você selecionou um ou mais sintomas que indicam risco imediato de complicação ou agravo à vida. É fundamental buscar auxílio médico hospitalar com máxima agilidade.';
      targetUnitTypes = [UNIT_TYPES.HOSPITAL, UNIT_TYPES.UPA];
      guidelines = [
        'Ligue para o SAMU 192 imediatamente ou dirija-se ao Pronto-Socorro Hospitalar mais próximo.',
        'Não tente dirigir veículos se estiver sentindo tonturas, dores no peito ou fraqueza súbita.',
        'Mantenha a pessoa calma e em repouso absoluto até a chegada do socorro.',
        'Não ingira medicamentos por conta própria antes da avaliação médica.',
      ];
    } else if (hasUrgent) {
      level = 'URGENCY';
      badge = {
        text: 'URGÊNCIA (UPA 24H)',
        color: '#FFFFFF',
        bgColor: '#E65100', // Laranja escuro / Âmbar
      };
      title = 'Atendimento de Urgência Recomendado';
      subtitle = 'Quadro agudo com necessidade de avaliação nas próximas horas';
      recommendedFacilityType = 'Unidade de Pronto Atendimento (UPA 24h)';
      emergencyPhoneShortcut = '192';
      explanation =
        'Seus sintomas indicam uma situação aguda (como febre alta refratária, dor intensa repentina ou ferimento recente) que necessita de avaliação rápida, exames pontuais e medicação na UPA.';
      targetUnitTypes = [UNIT_TYPES.UPA, UNIT_TYPES.HOSPITAL];
      guidelines = [
        'Dirija-se a uma UPA 24 horas aberta.',
        'Se houver piora brusca, falta de ar intensa ou perda de consciência, acione o SAMU 192.',
        'Mantenha-se hidratado e evite esforços físicos desnecessários.',
      ];
    } else {
      level = 'BASIC_CARE';
      badge = {
        text: 'ATENÇÃO BÁSICA (UBS)',
        color: '#FFFFFF',
        bgColor: '#2E7D32', // Verde
      };
      title = 'Atendimento na Unidade Básica de Saúde (UBS)';
      subtitle = 'Quadro leve, cuidados contínuos ou prevenção';
      recommendedFacilityType = 'UBS / Posto de Saúde';
      explanation =
        'Os sintomas informados são de evolução mais branda ou correspondem a cuidados preventivos e rotineiros. A UBS do seu bairro é o local mais preparado para o acolhimento humanizado, receitas e acompanhamento continuado.';
      targetUnitTypes = [UNIT_TYPES.UBS, UNIT_TYPES.POLICLINICA];
      guidelines = [
        'Procure a Unidade Básica de Saúde (UBS/Posto de Saúde) mais próxima de sua residência.',
        'Verifique os horários de atendimento da unidade (geralmente das 07:00 às 19:00).',
        'Se os sintomas piorarem significativamente ou surgirem febres altas resistentes, procure uma UPA 24h.',
      ];
    }

    // Busca unidades próximas aptas ao tipo de atendimento se o usuário forneceu localização
    let recommendedUnits: UnitWithDistance[] = [];
    if (latitude !== undefined && longitude !== undefined) {
      // Busca unidades que combinam com os tipos recomendados
      const nearbyPromises = targetUnitTypes.map((unitType) =>
        healthUnitService.findNearby({
          latitude,
          longitude,
          tipo: unitType,
          radiusKm,
          limit: 5,
        })
      );

      const results = await Promise.all(nearbyPromises);
      recommendedUnits = results.flat().sort((a, b) => a.distanceKm - b.distanceKm).slice(0, 8);
    }

    return {
      level,
      badge,
      title,
      subtitle,
      explanation,
      recommendedFacilityType,
      emergencyPhoneShortcut,
      selectedSymptomsSummary: matchedSymptoms.map((s) => ({
        id: s.id,
        name: s.name,
        category: s.category,
        adviceSnippet: s.adviceSnippet,
        isRedFlag: s.isRedFlag,
      })),
      practicalGuidelines: guidelines,
      whatToBring: [
        'Documento oficial de identificação com foto (RG, CNH)',
        'Cartão Nacional de Saúde (Cartão SUS) ou CPF',
        'Caderneta de vacinação (se for atendimento infantil ou imunização)',
        'Receitas de medicamentos de uso contínuo que você já toma',
      ],
      disclaimer:
        'AVISO IMPORTANTE: Esta orientação é de caráter estritamente educativo e informativo, baseada nos protocolos de acolhimento do SUS. Não constitui diagnóstico médico nem substitui avaliação clínica presencial por um profissional habilitado. Em caso de dúvidas graves ou perigo iminente à vida, ligue imediatamente 192 (SAMU).',
      recommendedUnits,
    };
  }

  private async buildDefaultGuidance(
    latitude?: number,
    longitude?: number,
    radiusKm = 25
  ): Promise<GuidanceResult> {
    let recommendedUnits: UnitWithDistance[] = [];
    if (latitude !== undefined && longitude !== undefined) {
      recommendedUnits = await healthUnitService.findNearby({
        latitude,
        longitude,
        radiusKm,
        limit: 5,
      });
    }

    return {
      level: 'BASIC_CARE',
      badge: {
        text: 'INFORMATIVO GERAL',
        color: '#FFFFFF',
        bgColor: '#1976D2',
      },
      title: 'Orientação Geral em Saúde',
      subtitle: 'Conheça os pontos de atendimento do SUS',
      explanation:
        'Selecione os sintomas que você ou seu familiar está sentindo para receber uma orientação direcionada sobre o ponto de atenção mais adequado (UBS para rotina ou UPA para urgências).',
      recommendedFacilityType: 'UBS para rotina / UPA para urgências',
      emergencyPhoneShortcut: '192',
      selectedSymptomsSummary: [],
      practicalGuidelines: [
        'Para consultas agendadas, vacinas e receitas: dirija-se à UBS.',
        'Para cortes, dores agudas e febre alta: procure uma UPA 24h.',
        'Para emergências com risco de morte: acione o SAMU 192.',
      ],
      whatToBring: [
        'Documento com foto (RG/CNH)',
        'Cartão SUS ou CPF',
      ],
      disclaimer:
        'AVISO IMPORTANTE: Este aplicativo tem finalidade exclusivamente orientativa e informativa. Não realiza diagnósticos médicos nem encaminhamentos oficiais. Em caso de emergência, ligue 192.',
      recommendedUnits,
    };
  }
}

export const guidanceService = new GuidanceService();
