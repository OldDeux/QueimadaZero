# Prioridade dos focos

Nem todo foco tem a mesma importância para a pessoa. O app classifica cada foco em prioridade **alta**, **média** ou **baixa** (#23). O código fica em `app/lib/features/focos/domain/usecases/classificar_prioridade.dart`.

## Onde aparece

* **Lista de focos da tela inicial.** Cada foco mostra o selo "Prioridade" com o nível escrito e com cor. A lista vem do mais importante para o menos importante e, no empate, do mais perto para o mais longe.
* **Alerta de proximidade** ([`alertas.md`](alertas.md)). O alerta mostra "Prioridade alta", "média" ou "baixa". Quando surgem vários focos de uma vez, o alerta que abre é o do mais importante, e não mais o do mais perto. Os alertas salvos antes da classificação ficam sem prioridade.

## Fórmula

Cada fator vira uma nota de 0 a 1. A pontuação é a média ponderada das notas:

```
pontuação = Σ (peso × nota) / Σ (peso dos fatores conhecidos)
```

| Fator | Peso | Nota |
| --- | --- | --- |
| Distância da pessoa | 0,40 | 1 até 2 km, caindo em linha reta até 0 nos 30 km |
| Ocupação do lugar do foco | 0,20 | área urbana ou construída 1; lavoura ou pasto 0,5; vegetação nativa 0 |
| Qualidade do ar onde a pessoa está (US AQI) | 0,15 | índice ÷ 200, até no máximo 1 |
| Relatos de fumaça agrupados com o foco | 0,15 | 1 − 0,5ⁿ: 1 relato 0,5; 2 relatos 0,75; 3 relatos 0,875 |
| Risco de fogo do INPE | 0,10 | baixo 0,25; moderado 0,5; alto 0,75; crítico 1 |

| Nível | Pontuação |
| --- | --- |
| Alta | 0,60 ou mais |
| Média | de 0,35 a 0,60 |
| Baixa | menos de 0,35 |

### Por que esses pesos

* **Distância é o maior peso.** É o único fator que sempre existe e o que mais muda o que a pessoa deve fazer. Um foco a até 2 km já é prioridade alta sozinho.
* **Ocupação vem em seguida** porque fogo perto de casas põe mais gente na fumaça e em risco direto.
* **Qualidade do ar e relatos** confirmam que a fumaça já chega às pessoas. Têm peso menor porque ainda não dizem qual foco é a origem.
* **Risco do INPE tem o menor peso.** Ele mede o quanto a vegetação da região está propensa a queimar, e não a gravidade do foco já aceso.

### Fatores sem fonte

Um fator sem dado sai da conta, e o peso dele é dividido entre os outros. Contar como zero baixaria a prioridade de todos os focos só porque a fonte não existe. Hoje ficam de fora:

* **Qualidade do ar:** o PR #74 conectou `indiceQualidadeArProvider` ao AQI mostrado na Home e na aba. Enquanto não há medição disponível, o fator sai da conta.
* **Relatos:** o `denunciasPorFocoProvider` lê a contagem do agrupamento ([`agrupamento-relatos.md`](agrupamento-relatos.md)), mas devolve `null` quando não há fonte de leitura. O Firestore já recebe ocorrências; a consulta por área para o agrupamento continua pendente.
* **Ocupação ou risco desconhecidos:** quando o INPE não informa.

## Ocupação do solo

O INPE cruza cada detecção com um mapa de vegetação e devolve a classe no campo `vegetacao`. O app lê esse campo em `FocoModel.ocupacaoDoInpe`:

| Classe do INPE | Ocupação |
| --- | --- |
| Corpos d'água / Solos expostos / Mineração / Áreas urbanas e construídas | Área urbana ou construída |
| Agricultura e diversos; Pastagens e gramíneas | Lavoura ou pasto |
| Florestas, savanas, caatinga, campinarana e as demais | Vegetação nativa |
| Campo vazio | Não informada |

O INPE junta as áreas urbanas com água, solo exposto e mineração numa classe só. Como não existe fogo na água, um foco nessa classe é tratado como área urbana. É uma aproximação: o mapa de vegetação não tem a resolução de um mapa de bairros. Num levantamento de 20 mil focos, 43 caíram nessa classe.

Quando detecções próximas são juntadas num foco só ([`focos.md`](focos.md)), o foco fica com a ocupação mais habitada entre elas.

## Testes

Em `app/test/features/focos/domain/classificar_prioridade_test.dart`:

* a nota de cada fator;
* um foco a 1 km é prioridade alta só pela distância;
* um foco em área urbana fica acima de um foco na mata;
* qualidade do ar ruim e relatos sobem a prioridade;
* um fator sem fonte sai da conta em vez de contar como zero.

Os testes da ordem dos alertas e da lista ficam em `alertas/domain/verificar_proximidade_test.dart` e `focos/presentation/focos_proximos_test.dart`.
