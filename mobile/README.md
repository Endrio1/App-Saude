# APP Saúde — aplicativo móvel

Aplicativo Flutter dedicado a Santarém, PA. O nome exibido no Android é **APP Saúde** (`android:label` no manifesto).

## Telas

- **Mapa:** unidades de saúde e busca por UBS, UPA e outros estabelecimentos do catálogo municipal.
- **Sintomas:** seleção de sintomas e orientação educativa processadas localmente.
- **Perfil:** nome opcional armazenado somente no aparelho e acesso às configurações de privacidade.
- **Unidade:** endereço, horário, serviços e demais informações disponíveis no catálogo local.

Não há tela geral de consulta de vacinas. O app não faz diagnóstico ou agendamento; em emergências, ligue 192 (SAMU).

## Catálogo e funcionamento offline

`assets/santarem_units.json` e `assets/symptoms.json` são empacotados no app. O catálogo de unidades é copiado para o armazenamento local na primeira execução. Ao abrir o app, o cliente consulta `GET /api/units/catalog` com o ETag salvo e substitui o cache somente quando a API informa que o conteúdo mudou. Se a conexão falhar, usa os dados locais. Distâncias, filtros e recomendação são calculados no aparelho.

## Configurar o Google Maps no Android

O manifesto usa o placeholder `MAPS_API_KEY`; a chave é carregada pelo Gradle na seguinte ordem: propriedade `MAPS_API_KEY`, propriedade `mapsApiKey` em `android/local.properties`, ou variável de ambiente `MAPS_API_KEY`.

Para desenvolvimento local, adicione ao arquivo `mobile/android/local.properties` existente, sem apagar a linha `sdk.dir`:

```properties
mapsApiKey=SUA_CHAVE_DO_MAPS
```

O arquivo `local.properties` não deve ser commitado. No Google Cloud, habilite e restrinja a chave ao **Maps SDK for Android**, ao application ID `com.example.app_saude` e aos certificados SHA-1 adequados. Para usar a variável de ambiente, exporte `MAPS_API_KEY` antes de executar o Flutter.

## Executar

Com Flutter e Android SDK instalados e configurados:

```bash
flutter pub get
flutter run
```

A URL padrão da API atende ao emulador Android: `http://10.0.2.2:3000/api`. Para um aparelho físico, altere a URL na tela de **Configurações e privacidade** para o endereço do computador na rede local. Veja a configuração do backend no [README principal](../README.md).
