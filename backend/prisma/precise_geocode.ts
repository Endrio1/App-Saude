// This legacy script used unverified hard-coded points and a public geocoder fallback.
// It is intentionally disabled so it cannot overwrite real clinic locations.
console.error(
  'Geocodificação desativada: este script pode produzir posições não verificadas. ' +
    'Use os campos LATITUDE e LONGITUDE da extração oficial de estabelecimentos do CNES.',
);
process.exitCode = 1;
