// This legacy script used random neighborhood offsets and city-center fallbacks.
// It is intentionally disabled so it cannot overwrite real clinic locations.
console.error(
  'Geocodificação desativada: este script atribuía posições aproximadas ou aleatórias. ' +
    'Use os campos LATITUDE e LONGITUDE da extração oficial de estabelecimentos do CNES.',
);
process.exitCode = 1;
