import { PrismaClient } from '@prisma/client';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Iniciando seed do banco de dados...');

  // Seeds are additive: never wipe a municipal catalog during setup.
  const servicesData = [
    {
      name: 'Acolhimento com Classificação de Risco',
      category: 'Triagem e Enfermagem',
      description: 'Avaliação inicial para determinar a prioridade do atendimento.',
    },
    {
      name: 'Consulta com Clínico Geral',
      category: 'Médico',
      description: 'Consultas médicas agendadas ou de demanda espontânea para queixas comuns e rotina.',
    },
    {
      name: 'Consulta Pediátrica',
      category: 'Médico',
      description: 'Atendimento voltado a bebês, crianças e adolescentes.',
    },
    {
      name: 'Pré-natal e Puericultura',
      category: 'Atenção Básica',
      description: 'Acompanhamento contínuo da gestante e do desenvolvimento do bebê.',
    },
    {
      name: 'Sala de Vacinas',
      category: 'Imunização',
      description: 'Aplicação de vacinas do Calendário Nacional de Imunização do SUS.',
    },
    {
      name: 'Curativos e Tratamento de Feridas',
      category: 'Enfermagem',
      description: 'Higienização, troca de curativos e cuidados pós-cirúrgicos ou feridas crônicas.',
    },
    {
      name: 'Aferição de Pressão e Glicemia Capilar',
      category: 'Enfermagem',
      description: 'Monitoramento rápido de sinais vitais e níveis de açúcar no sangue.',
    },
    {
      name: 'Farmácia Básica / Distribuição de Medicamentos',
      category: 'Farmácia',
      description: 'Dispensação gratuita de medicamentos da Relação Municipal de Medicamentos Essenciais (REMUME).',
    },
    {
      name: 'Atendimento Odontológico',
      category: 'Odontologia',
      description: 'Prevenção, limpeza, restauração e extrações simples.',
    },
    {
      name: 'Testes Rápidos (HIV, Sífilis, Hepatites e Dengue)',
      category: 'Diagnóstico Rápido',
      description: 'Testes com resultado em cerca de 15 a 30 minutos com sigilo absoluto.',
    },
    {
      name: 'Sutura de Pequenos Ferimentos e Cortes',
      category: 'Urgência',
      description: 'Fechamento cirúrgico de lacerações na pele sob anestesia local.',
    },
    {
      name: 'Inalação e Nebulização',
      category: 'Urgência e Enfermagem',
      description: 'Tratamento imediato de crises respiratórias e broncoespasmo.',
    },
    {
      name: 'Estabilização de Urgência e Emergência 24h',
      category: 'Urgência',
      description: 'Atendimento com leitos de observação para pacientes agudos e suporte ventilatório.',
    },
    {
      name: 'Raio-X e Eletrocardiograma (ECG)',
      category: 'Exames de Urgência',
      description: 'Exames complementares imediatos para avaliação de dores no peito ou fraturas.',
    },
    {
      name: 'Hidratação Venosa e Medicação Injetável',
      category: 'Urgência e Enfermagem',
      description: 'Administração intravenosa de soro, analgésicos e antieméticos.',
    },
  ];

  const createdServices = new Map<string, string>();
  for (const s of servicesData) {
    const created = await prisma.servico.upsert({
      where: { name: s.name }, create: s, update: { category: s.category, description: s.description },
    });
    createdServices.set(s.name, created.id);
  }
  console.log(`✅ ${createdServices.size} serviços cadastrados.`);

  // 3. Criar Vacinas do SUS
  const vaccinesData = [
    {
      name: 'Influenza (Gripe)',
      targetGroup: 'Idosos, crianças de 6 meses a 5 anos, gestantes e doentes crônicos',
      description: 'Protege contra cepas do vírus Influenza A e B atualizadas anualmente.',
    },
    {
      name: 'Covid-19',
      targetGroup: 'Crianças, idosos, imunocomprometidos e grupos prioritários',
      description: 'Vacina atualizada contra variantes do Coronavírus.',
    },
    {
      name: 'Febre Amarela',
      targetGroup: 'A partir de 9 meses de vida e adultos até 59 anos',
      description: 'Dose única de imunização preventiva para Febre Amarela.',
    },
    {
      name: 'Tríplice Viral (Sarampo, Caxumba e Rubéola)',
      targetGroup: 'Crianças a partir de 1 ano e adultos até 59 anos',
      description: 'Proteção contra vírus causadores de sarampo, caxumba e rubéola.',
    },
    {
      name: 'Dupla Adulto (dT - Difteria e Tétano)',
      targetGroup: 'Adultos com reforço a cada 10 anos',
      description: 'Imunização preventiva para tétano acidental e difteria.',
    },
    {
      name: 'Hepatite B',
      targetGroup: 'Todas as faixas etárias',
      description: 'Previne a infecção crônica pelo vírus da Hepatite B.',
    },
    {
      name: 'HPV (Papilomavírus Humano)',
      targetGroup: 'Meninos e meninas de 9 a 14 anos',
      description: 'Previne contra os principais subtipos causadores de câncer de colo de útero e verrugas genitais.',
    },
    {
      name: 'Meningocócica C / ACWY',
      targetGroup: 'Bebês aos 3 e 5 meses e adolescentes de 11 a 14 anos',
      description: 'Protege contra as principais bactérias causadoras de meningite meningocócica.',
    },
    {
      name: 'Pentavalente (DTP + Hib + Hep B)',
      targetGroup: 'Bebês aos 2, 4 e 6 meses',
      description: 'Proteção combinada contra 5 doenças graves da infância.',
    },
    {
      name: 'BCG',
      targetGroup: 'Recém-nascidos ao nascer',
      description: 'Previne formas graves de tuberculose pulmonar e meníngea.',
    },
  ];

  const createdVaccines = new Map<string, string>();
  for (const v of vaccinesData) {
    const created = await prisma.vacina.upsert({
      where: { name: v.name }, create: v, update: { targetGroup: v.targetGroup, description: v.description },
    });
    createdVaccines.set(v.name, created.id);
  }
  console.log(`✅ ${createdVaccines.size} vacinas cadastradas.`);

  // 4. Catálogo de UBS de Santarém a partir do extrato CNES 2026/08 fornecido.
  // A planilha não contém coordenadas: preservamos as posições já associadas por
  // CNES ao mapa de referência e mantemos null quando não há posição confirmada.
  interface CnesUnitRecord {
    cnes: string;
    nome: string;
    tipo: string;
    endereco: string;
    bairro: string;
    cep: string | null;
    telefone: string | null;
    horarioFuncionamento: string;
    is24h: boolean;
    latitude: number | null;
    longitude: number | null;
    services: string[];
    vaccines: string[];
  }

  const santaremUnits: CnesUnitRecord[] = JSON.parse(
    readFileSync(join(__dirname, 'data', 'santarem_ubs_2026_08.json'), 'utf8'),
  );
  for (const unit of santaremUnits) {
    const unitData = {
        cnes: unit.cnes,
        nome: unit.nome,
        tipo: unit.tipo,
        endereco: unit.endereco,
        bairro: unit.bairro,
        cep: unit.cep,
        telefone: unit.telefone,
        horarioFuncionamento: unit.horarioFuncionamento,
        is24h: unit.is24h,
        latitude: unit.latitude,
        longitude: unit.longitude,
    };
    const createdUnit = await prisma.unidadeSaude.upsert({
      where: { cnes: unit.cnes },
      create: unitData,
      update: unitData,
    });

    // Associar Serviços
    for (const servName of unit.services) {
      const servId = createdServices.get(servName);
      if (servId) {
        await prisma.unidadeSaudeServico.upsert({
          where: {
            unidadeId_servicoId: {
              unidadeId: createdUnit.id,
              servicoId: servId,
            },
          },
          create: {
            unidadeId: createdUnit.id,
            servicoId: servId,
            isAvailable: true,
          },
          update: { isAvailable: true },
        });
      }
    }

    // Associar Vacinas
    for (const vacName of unit.vaccines) {
      const vacId = createdVaccines.get(vacName);
      if (vacId) {
        await prisma.unidadeSaudeVacina.upsert({
          where: {
            unidadeId_vacinaId: {
              unidadeId: createdUnit.id,
              vacinaId: vacId,
            },
          },
          create: {
            unidadeId: createdUnit.id,
            vacinaId: vacId,
            inStock: true,
          },
          update: { inStock: true },
        });
      }
    }
  }

  console.log(`✅ ${santaremUnits.length} unidades de Santarém cadastradas com serviços e vacinas vinculados.`);
  console.log('🎉 Seed finalizado com sucesso!');
}

main()
  .catch((e) => {
    console.error('❌ Erro no seed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
