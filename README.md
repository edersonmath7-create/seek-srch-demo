# SEEK.srch: apresentação demo

**Abrir:** https://edersonmath7-create.github.io/seek-srch-demo/

Doze meses de estrutura em quatro mercados: XAUUSD, EURUSD, EURGBP e USDJPY, de janeiro a 16 de dezembro de 2026. Funciona no computador e no celular.

Também em [PDF](apresentacao.pdf).

## Testar no MetaTrader 5

Funciona no MT5 de computador. O MT5 do celular e o do navegador não aceitam indicadores.

**Windows**, no PowerShell:

```
irm https://edersonmath7-create.github.io/seek-srch-demo/instalar.ps1 | iex
```

**Mac e Linux**, no Terminal:

```
curl -fsSL https://edersonmath7-create.github.io/seek-srch-demo/instalar.sh | bash
```

No fim, o instalador pergunta se o SEEK pode se atualizar sozinho, uma vez por dia. Só liga com o seu sim, baixa apenas o indicador, confere o SHA-256 antes de trocar e mostra como parar. Depois de uma atualização, reinicie o MT5.

Quem já tem uma versão anterior precisa rodar o comando uma vez.

### Instalar à mão

1. No computador, baixe o [SEEK.srch-demo.ex5](https://edersonmath7-create.github.io/seek-srch-demo/SEEK.srch-demo.ex5).
2. No MT5, abra Arquivo > Abrir Pasta de Dados > MQL5 > Indicators e cole o arquivo.
3. Reinicie o MT5 e arraste o SEEK para um gráfico M5. Se não abrir, atualize o MT5 em Ajuda > Verificar atualizações.

Estudado em XAUUSD, EURUSD, EURGBP e USDJPY. O dia começa à meia-noite do servidor: em outra corretora, o canal pode ser diferente. Só o indicador compilado é distribuído, sem o código-fonte.

Versão 4.72, de 19/12/2026. SHA-256: `0d62a1984728fc26e563f5e7346ab2a7c859a2448b27e0ef8ed624d49ccf374a`

## O que é

O SEEK.srch é um indicador de leitura do gráfico. Desenha o canal de abertura (CA), o C1 e as expansões com a mesma regra em todo mercado. Não envia ordens e não indica compra ou venda.

Material de estudo. Não é recomendação de investimento nem promessa de resultado.
