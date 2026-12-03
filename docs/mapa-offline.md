# Mapa sem internet

Quem mora em área rural pode abrir o app sem sinal. Por isso, o mapa guarda no celular os pedaços que a pessoa já viu, e os focos ficam salvos da última busca (#19). O código fica em `app/lib/features/focos/data/datasources/mapa_salvo.dart`.

## Por que não há botão "baixar o mapa"

O mapa usa os pedaços (tiles) do OpenStreetMap. A [política de uso](https://operations.osmfoundation.org/policies/tiles/) dele:

* **proíbe** baixar áreas que a pessoa não está vendo, como um botão "baixar para uso offline";
* **permite e pede** guardar os pedaços já vistos, seguindo os cabeçalhos de cache ou, quando eles não puderem ser lidos, por pelo menos sete dias.

Então o app guarda só o que já apareceu na tela. Na prática, a região onde a pessoa mora e que ela costuma olhar fica disponível sem sinal. Baixar uma região inteira pediria outro provedor de mapas, que em geral exige chave de API e pode ser pago.

## Como funciona

* **Com internet:** o pedaço é baixado e guardado. Quando a validade mandada pelo servidor vence, o app confere de novo com a ETag, e o servidor só manda o pedaço se ele mudou.
* **Sem internet ou com o servidor fora do ar:** o app usa o pedaço guardado, mesmo vencido.
* **Pedaço nunca visto:** fica em branco sem internet.
* **Limpeza:** ao abrir o app, os pedaços guardados há mais de 30 dias (`validadeMapaSalvo`) são apagados.

No celular, os pedaços ficam numa pasta do app. Na Web, no armazenamento do navegador (IndexedDB). Se não for possível abrir esse armazenamento, o mapa funciona só com internet e o app abre normalmente.

## Focos

Os focos já ficam salvos da última busca ([`focos.md`](focos.md)). Sem internet, o mapa mostra os focos salvos com o aviso "Não foi possível atualizar. Mostrando os focos salvos" e a hora em que foram obtidos.

## Testes

Em `app/test/features/focos/data/mapa_salvo_test.dart`:

* sem internet, usa o pedaço já visto;
* com o servidor fora do ar, usa o pedaço salvo;
* com internet, confere o pedaço vencido com a ETag antes de usar;
* pedaço nunca visto não aparece sem internet;
* o mapa salvo dura mais que os 7 dias pedidos pelo OpenStreetMap.

Nos testes de tela, o `TileProviderFalso` continua evitando a rede.
