import { PrismaClient, HealthUnitType } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Iniciando seed do banco de dados...');

  // 1. Limpar registros existentes
  await prisma.healthUnitService.deleteMany();
  await prisma.healthUnitVaccine.deleteMany();
  await prisma.healthUnit.deleteMany();
  await prisma.service.deleteMany();
  await prisma.vaccine.deleteMany();

  // 2. Criar Serviços do SUS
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
    const created = await prisma.service.create({ data: s });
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
    const created = await prisma.vaccine.create({ data: v });
    createdVaccines.set(v.name, created.id);
  }
  console.log(`✅ ${createdVaccines.size} vacinas cadastradas.`);

  // 4. Criar Unidades de Saúde Reais e Estruturadas
  const healthUnitsData = [
    {
      name: 'UBS Vila Mariana - Dr. Alberto Sabin',
      tradeName: 'Posto de Saúde Vila Mariana',
      type: HealthUnitType.UBS,
      address: 'Rua Domingos de Morais',
      number: '1240',
      neighborhood: 'Vila Mariana',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '04010-100',
      phone: '(11) 5571-0299',
      openingHours: 'Segunda a Sexta: 07:00 às 19:00',
      is24Hours: false,
      latitude: -23.5882,
      longitude: -46.6385,
      services: [
        'Acolhimento com Classificação de Risco',
        'Consulta com Clínico Geral',
        'Consulta Pediátrica',
        'Pré-natal e Puericultura',
        'Sala de Vacinas',
        'Curativos e Tratamento de Feridas',
        'Aferição de Pressão e Glicemia Capilar',
        'Farmácia Básica / Distribuição de Medicamentos',
        'Atendimento Odontológico',
        'Testes Rápidos (HIV, Sífilis, Hepatites e Dengue)',
      ],
      vaccines: [
        'Influenza (Gripe)',
        'Covid-19',
        'Febre Amarela',
        'Tríplice Viral (Sarampo, Caxumba e Rubéola)',
        'Dupla Adulto (dT - Difteria e Tétano)',
        'Hepatite B',
        'HPV (Papilomavírus Humano)',
        'Meningocócica C / ACWY',
        'Pentavalente (DTP + Hib + Hep B)',
        'BCG',
      ],
    },
    {
      name: 'UBS Santa Cecília',
      tradeName: 'Posto de Saúde Santa Cecília',
      type: HealthUnitType.UBS,
      address: 'Rua Vitorino Carmilo',
      number: '599',
      neighborhood: 'Santa Cecília',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '01153-000',
      phone: '(11) 3666-4550',
      openingHours: 'Segunda a Sexta: 07:00 às 19:00 | Sábado: 08:00 às 14:00 (Vacinação)',
      is24Hours: false,
      latitude: -23.5312,
      longitude: -46.6548,
      services: [
        'Acolhimento com Classificação de Risco',
        'Consulta com Clínico Geral',
        'Sala de Vacinas',
        'Curativos e Tratamento de Feridas',
        'Aferição de Pressão e Glicemia Capilar',
        'Farmácia Básica / Distribuição de Medicamentos',
        'Atendimento Odontológico',
        'Testes Rápidos (HIV, Sífilis, Hepatites e Dengue)',
      ],
      vaccines: [
        'Influenza (Gripe)',
        'Covid-19',
        'Tríplice Viral (Sarampo, Caxumba e Rubéola)',
        'Dupla Adulto (dT - Difteria e Tétano)',
        'Hepatite B',
        'Febre Amarela',
      ],
    },
    {
      name: 'UBS Bela Vista - Walter Elias',
      tradeName: 'Posto Bela Vista',
      type: HealthUnitType.UBS,
      address: 'Rua Barata Ribeiro',
      number: '410',
      neighborhood: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '01308-000',
      phone: '(11) 3257-8812',
      openingHours: 'Segunda a Sexta: 07:00 às 19:00',
      is24Hours: false,
      latitude: -23.5558,
      longitude: -46.6515,
      services: [
        'Acolhimento com Classificação de Risco',
        'Consulta com Clínico Geral',
        'Consulta Pediátrica',
        'Pré-natal e Puericultura',
        'Sala de Vacinas',
        'Aferição de Pressão e Glicemia Capilar',
        'Farmácia Básica / Distribuição de Medicamentos',
      ],
      vaccines: [
        'Influenza (Gripe)',
        'Covid-19',
        'Febre Amarela',
        'Dupla Adulto (dT - Difteria e Tétano)',
        'HPV (Papilomavírus Humano)',
      ],
    },
    {
      name: 'UPA 24h Vergueiro',
      tradeName: 'UPA Vergueiro',
      type: HealthUnitType.UPA,
      address: 'Rua Vergueiro',
      number: '2350',
      neighborhood: 'Vila Mariana',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '04102-000',
      phone: '(11) 5082-3400',
      emergencyPhone: '192',
      openingHours: 'Atendimento ininterrupto 24 horas por dia, 7 dias por semana',
      is24Hours: true,
      latitude: -23.5855,
      longitude: -46.6368,
      services: [
        'Acolhimento com Classificação de Risco',
        'Sutura de Pequenos Ferimentos e Cortes',
        'Inalação e Nebulização',
        'Estabilização de Urgência e Emergência 24h',
        'Raio-X e Eletrocardiograma (ECG)',
        'Hidratação Venosa e Medicação Injetável',
        'Aferição de Pressão e Glicemia Capilar',
        'Curativos e Tratamento de Feridas',
      ],
      vaccines: [
        'Dupla Adulto (dT - Difteria e Tétano)', // profilaxia de tétano pós-ferimento
      ],
    },
    {
      name: 'UPA 24h Mooca',
      tradeName: 'UPA Mooca',
      type: HealthUnitType.UPA,
      address: 'Rua dos Trilhos',
      number: '869',
      neighborhood: 'Mooca',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '03168-010',
      phone: '(11) 2692-7100',
      emergencyPhone: '192',
      openingHours: 'Atendimento ininterrupto 24 horas por dia, 7 dias por semana',
      is24Hours: true,
      latitude: -23.5518,
      longitude: -46.6022,
      services: [
        'Acolhimento com Classificação de Risco',
        'Sutura de Pequenos Ferimentos e Cortes',
        'Inalação e Nebulização',
        'Estabilização de Urgência e Emergência 24h',
        'Raio-X e Eletrocardiograma (ECG)',
        'Hidratação Venosa e Medicação Injetável',
        'Aferição de Pressão e Glicemia Capilar',
      ],
      vaccines: [
        'Dupla Adulto (dT - Difteria e Tétano)',
      ],
    },
    {
      name: 'Hospital Municipal Dr. Arthur Ribeiro de Saboya',
      tradeName: 'Hospital Jabaquara',
      type: HealthUnitType.HOSPITAL,
      address: 'Avenida Francisco de Paula Quintanilha Ribeiro',
      number: '860',
      neighborhood: 'Jabaquara',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '04330-020',
      phone: '(11) 5013-5000',
      emergencyPhone: '192',
      openingHours: 'Pronto-Socorro 24 Horas / Emergência Geral e Trauma',
      is24Hours: true,
      latitude: -23.6475,
      longitude: -46.6433,
      services: [
        'Acolhimento com Classificação de Risco',
        'Estabilização de Urgência e Emergência 24h',
        'Sutura de Pequenos Ferimentos e Cortes',
        'Raio-X e Eletrocardiograma (ECG)',
        'Hidratação Venosa e Medicação Injetável',
        'Inalação e Nebulização',
      ],
      vaccines: [
        'Dupla Adulto (dT - Difteria e Tétano)',
      ],
    },
    {
      name: 'Hospital Municipal Infantil Menino Jesus',
      tradeName: 'Hospital Menino Jesus (Pediatria)',
      type: HealthUnitType.HOSPITAL,
      address: 'Rua dos Ingleses',
      number: '258',
      neighborhood: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '01329-000',
      phone: '(11) 3016-5300',
      emergencyPhone: '192',
      openingHours: 'Pronto-Socorro Infantil 24 Horas',
      is24Hours: true,
      latitude: -23.5601,
      longitude: -46.6492,
      services: [
        'Acolhimento com Classificação de Risco',
        'Consulta Pediátrica',
        'Estabilização de Urgência e Emergência 24h',
        'Inalação e Nebulização',
        'Hidratação Venosa e Medicação Injetável',
        'Raio-X e Eletrocardiograma (ECG)',
      ],
      vaccines: [],
    },
    {
      name: 'Policlínica Municipal da Sé',
      tradeName: 'Policlínica Sé',
      type: HealthUnitType.POLICLINICA,
      address: 'Avenida da Liberdade',
      number: '480',
      neighborhood: 'Liberdade',
      city: 'São Paulo',
      state: 'SP',
      zipCode: '01502-001',
      phone: '(11) 3241-2188',
      openingHours: 'Segunda a Sexta: 07:00 às 18:00',
      is24Hours: false,
      latitude: -23.5574,
      longitude: -46.6341,
      services: [
        'Consulta com Clínico Geral',
        'Atendimento Odontológico',
        'Farmácia Básica / Distribuição de Medicamentos',
        'Aferição de Pressão e Glicemia Capilar',
        'Testes Rápidos (HIV, Sífilis, Hepatites e Dengue)',
      ],
      vaccines: [
        'Influenza (Gripe)',
        'Covid-19',
        'Dupla Adulto (dT - Difteria e Tétano)',
      ],
    },
  ];

  for (const unit of healthUnitsData) {
    const createdUnit = await prisma.healthUnit.create({
      data: {
        name: unit.name,
        tradeName: unit.tradeName,
        type: unit.type,
        address: unit.address,
        number: unit.number,
        neighborhood: unit.neighborhood,
        city: unit.city,
        state: unit.state,
        zipCode: unit.zipCode,
        phone: unit.phone,
        emergencyPhone: unit.emergencyPhone,
        openingHours: unit.openingHours,
        is24Hours: unit.is24Hours,
        latitude: unit.latitude,
        longitude: unit.longitude,
      },
    });

    // Associar Serviços
    for (const servName of unit.services) {
      const servId = createdServices.get(servName);
      if (servId) {
        await prisma.healthUnitService.create({
          data: {
            healthUnitId: createdUnit.id,
            serviceId: servId,
            isAvailable: true,
          },
        });
      }
    }

    // Associar Vacinas
    for (const vacName of unit.vaccines) {
      const vacId = createdVaccines.get(vacName);
      if (vacId) {
        await prisma.healthUnitVaccine.create({
          data: {
            healthUnitId: createdUnit.id,
            vaccineId: vacId,
            inStock: true,
          },
        });
      }
    }
  }

  console.log(`✅ ${healthUnitsData.length} unidades de saúde cadastradas com serviços e vacinas vinculados.`);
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
