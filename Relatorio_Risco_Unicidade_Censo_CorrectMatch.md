# Unicidade em microdados censitários e risco de divulgação

**Reprodução do CorrectMatch no arquivo de pessoas do Censo 2010 do Rio Grande do Sul e no corpus ADULT do artigo**  
Relatório acadêmico | 3 de dezembro de 2026

## Resumo executivo

No arquivo amostral público do Rio Grande do Sul, a contagem observada encontrou **42,38% de registros únicos** quando se combinam seis quase-identificadores. O modelo CorrectMatch estimou 48,65% (média dos dez ajustes). Essa diferença deve ser informada: a estimativa ficou 6,27 pontos percentuais acima do valor observado.

Também foi feita uma **análise complementar sem cor/raça (V0606) nos quase-identificadores**. Com cinco atributos comuns — idade, sexo, instrução, município e ocupação — 57,54% dos registros válidos ficaram em grupos homogêneos quanto à cor/raça; 51,50% quanto à religião; e entre 61,94% e 85,17%, conforme a pergunta de funcionalidade. Essa parte foi calculada por contagem exata no arquivo completo. **Não foi um novo ajuste da cópula nem um resultado estimado pelo CorrectMatch.**

Esses dados são um alerta condicional sobre possível inferência de características sensíveis caso alguém conheça os quase-identificadores e encontre o grupo correspondente. Não demonstram que uma pessoa possa ser identificada. Nenhum registro foi associado a fontes externas ou a uma pessoa real. A comparação exploratória de κ individual mostrou diferenças, mas não reproduz a validação individual do artigo e, sozinha, não permite concluir que o modelo esteja mal calibrado.

## 1. Dados e desenho do experimento

A análise usa a implementação oficial **CorrectMatch.jl 1.4.1**, sem reimplementar a cópula. Para a base própria do artigo, foi usado o corpus ADULT (`adults.csv`) do demo oficial `pycorrectmatch`, ligado à base Adult Income da UCI. É um recorte do experimento do artigo, não uma repetição de todas as combinações e bases publicadas.

O arquivo `Amostra_Pessoas_43.txt` contém **1.388.443 registros** de pessoas do Rio Grande do Sul, referentes ao Censo 2010. É um microdado amostral, não o universo completo do Censo nem toda a população do estado. Para o exercício, o arquivo completo foi tratado como a população de referência.

### Configurações do CorrectMatch

| Base | Referência | Amostra de ajuste | Quase-identificadores |
|---|---:|---:|---|
| ADULT/UCI | 32.561 | 326 (1,001%) | Idade, sexo, raça e escolaridade (`education-num`) |
| Censo RS, 4 QIs | 1.388.443 | 13.884 (1,000%) | Idade, sexo, cor/raça e nível de instrução |
| Censo RS, 6 QIs | 1.388.443 | 13.884 (1,000%) | Os quatro anteriores, mais município e ocupação |

No Censo, os códigos do modelo são V6036 (idade), V0601 (sexo), V0606 (cor/raça), V6400 (instrução), V0002 (município) e V6461 (ocupação). Campos vazios nos QIs foram mantidos como categoria 0. A variável V6531 é rendimento domiciliar per capita; foi tratada apenas como dado econômico complementar, não como dado sensível da lista do art. 5º, II, da LGPD.

Em cada configuração, foram sorteadas dez amostras independentes de 1%, usando dez sementes. A cópula gaussiana foi ajustada somente na amostra com `CorrectMatch.fit_mle`, marginais exatas, `adaptative_threshold=100` e `mi_abs_tol=1e-5`; os outros parâmetros ficaram no padrão do pacote. Cada ajuste gerou uma população sintética do tamanho da referência.

Foram avaliados até 30 alvos por repetição para κ individual, retirados da própria amostra usada no ajuste. O valor empírico foi calculado como 1 dividido pela frequência do mesmo perfil no arquivo completo; o estimado veio de `CorrectMatch.individual_correctness`.

### Significado das métricas

- **Unicidade:** proporção de registros cujo perfil de QIs aparece uma única vez na referência.
- **κ agregado:** proporção de perfis distintos em relação ao número de registros, calculada com `CorrectMatch.correctness`.
- **κ individual:** estimativa de chance de acerto associada a um perfil observado; a comparação empírica no arquivo fixo é 1 dividido pela frequência daquele perfil.
- As médias e desvios padrão abaixo descrevem a variação nos dez sorteios e ajustes. **Não são intervalos formais de confiança.**

## 2. Resultados do modelo oficial

| Configuração | Unicidade observada | Unicidade estimada (média ± DP) | κ agregado observado | κ agregado estimado (média ± DP) | κ individual empírico médio | κ individual estimado médio | MAE κ individual (exploratório) |
|---|---:|---:|---:|---:|---:|---:|---:|
| ADULT, 4 QIs | 3,894% | 3,883% ± 0,356 p.p. | 10,304% | 10,724% ± 0,671 p.p. | 11,169% | 94,886% | 86,178 p.p. |
| Censo RS, 4 QIs | 0,0261% | 0,0222% ± 0,0014 p.p. | 0,2349% | 0,2825% ± 0,0048 p.p. | 0,1995% | 1,085% | 1,012 p.p. |
| Censo RS, 6 QIs | 42,381% | 48,647% ± 0,264 p.p. | 54,578% | 56,730% ± 0,232 p.p. | 54,205% | 75,662% | 26,274 p.p. |

![Unicidade exata conforme a quantidade de QIs](Figura_1_Unicidade.png)

*Figura 1. Contagem exata da unicidade no arquivo completo do RS ao acrescentar atributos. As configurações de sete a nove QIs são contagens exatas; não tiveram novo ajuste da cópula.*

![Comparação das estimativas do CorrectMatch com os valores de referência](Figura_2_Calibracao.png)

*Figura 2. Cada caixa compara a estimativa com o valor de referência nas dez repetições. 1× significa igualdade; 2× significa que a estimativa é duas vezes o comparador. No painel de κ individual, a razão não é uma probabilidade: pode ser maior que 1× mesmo quando as duas probabilidades estão abaixo de 100%.*

As médias de κ individual diferem bastante: no ADULT, 94,89% estimados contra 11,17% empíricos; no Censo com quatro QIs, 1,09% contra 0,20%; com seis QIs, 75,66% contra 54,21%. Todas são probabilidades abaixo de 100%. No gráfico, fatores acima de 1× significam que a estimativa é maior que o comparador, não que κ ultrapasse 100%.

**Limite da comparação:** este diagnóstico não replica a validação individual do artigo. Aqui, os 30 alvos de cada repetição foram sorteados da própria amostra usada no ajuste; comparamos κ do modelo para uma população sintética com 1/frequência no arquivo fixo. No artigo, os alvos de teste são independentes do ajuste e a validação principal compara a unicidade estimada com o resultado observado único/não único, usando AUC e Brier. Portanto, a diferença observada aqui não basta para concluir que o CorrectMatch esteja mal calibrado no protocolo do artigo.

As contagens diretas de unicidade continuam sendo observações do arquivo, embora não provem ligação com uma pessoa. As métricas agregadas do modelo também não são exatas: com seis QIs, a unicidade estimada ficou 6,27 p.p. acima da observada; com quatro QIs, a diferença absoluta é pequena, mas relevante em relação ao nível muito baixo.

**Importante:** o modelo de seis QIs inclui cor/raça. Esse resultado mede unicidade quando raça é um dos quase-identificadores; não testa se raça pode ser inferida como atributo desconhecido.

## 3. Dados sensíveis que o Censo coleta

A LGPD considera sensíveis, quando vinculados a uma pessoa natural, dados sobre origem racial ou étnica, convicção religiosa, saúde e vida sexual, entre outras categorias. O dicionário do Censo 2010 identifica os seguintes campos:

| Tema | Campo no Censo 2010 | Leitura para privacidade |
|---|---|---|
| Origem racial/étnica | V0606 — cor ou raça | Categoria expressamente incluída na definição legal de dado sensível. |
| Convicção religiosa | V6121 — religião ou culto | Categoria expressamente incluída na definição legal de dado sensível. |
| Saúde/funcionalidade | V0614–V0617 — visão, audição, locomoção e deficiência mental/intelectual | Respostas sobre dificuldades funcionais relacionadas à saúde; não equivalem a prontuário ou diagnóstico clínico. |
| Relação íntima | V0502 — cônjuge ou companheiro(a) do mesmo sexo (código 03) | Registra uma relação familiar. Pode expor informação íntima, mas não determina orientação sexual ou práticas sexuais. |

### Rodada complementar sem cor/raça nos QIs

Para analisar se os QIs poderiam concentrar atributos sensíveis que não fossem conhecidos, foi feita uma análise complementar **retirando V0606 (cor/raça) do conjunto de QIs**:

| Conjunto | QIs usados |
|---|---|
| 4 QIs sem raça | Idade, sexo, instrução e município |
| 5 QIs sem raça | Os quatro anteriores, mais ocupação |

Cor/raça, religião e cada quesito funcional ficaram fora dos QIs e foram analisados como atributos-alvo. Para cada perfil de QIs no arquivo completo, verificou-se se as respostas válidas observadas concordavam. Respostas ignoradas ou ausentes foram excluídas da comparação.

**Essa rodada foi uma contagem exata no arquivo de referência; não teve novo ajuste de cópula nem nova estimativa CorrectMatch.** Portanto, seus resultados são descritivos e complementares ao experimento modelado.

![Homogeneidade dos atributos sensíveis com raça fora dos QIs](Figura_3_Homogeneidade.png)

*Figura 3. Percentual de registros válidos em grupos de QIs nos quais as respostas válidas observadas compartilham a mesma categoria. QI4 = idade, sexo, instrução e município; QI5 acrescenta ocupação.*

Com cinco QIs, grupos homogêneos reuniam 57,54% dos registros para cor/raça, 51,50% para religião e 61,94%–85,17% nos quatro quesitos funcionais.

**Em princípio, uma porcentagem maior acende um alerta maior:** se alguém souber os cinco dados do perfil e encontrar o grupo correspondente, fica mais fácil deduzir a categoria sensível daquela pessoa. Essa é uma possibilidade condicional, não uma probabilidade real de identificação. A frequência de cada resposta também influencia a medida; por exemplo, uma resposta muito comum pode produzir homogeneidade alta sem demonstrar exposição de um grupo raro.

## 4. Como a exposição pode causar dano

Os cenários abaixo são consequências possíveis caso uma informação auxiliar permitisse associar um perfil a uma pessoa ou grupo. Não foram observados ataques, discriminação ou identificação nesta análise.

- **Cor/raça — discriminação e vigilância:** a associação de um perfil sociodemográfico à raça/cor poderia apoiar exclusão injusta em serviços, seleção discriminatória ou monitoramento direcionado de comunidades.
- **Religião — perseguição e manipulação:** religião inferida ou revelada poderia facilitar assédio, intimidação ou mensagens manipuladoras dirigidas a uma comunidade.
- **Deficiência — estigma e tratamento desigual:** respostas funcionais relacionadas à saúde poderiam ser usadas para constranger alguém, negar oportunidades ou explorar necessidades de acessibilidade e assistência. Uma resposta censitária não é uma avaliação médica individual.
- **Relação do mesmo sexo — exposição íntima:** a categoria familiar poderia expor uma relação que seus integrantes não desejem tornar pública, favorecendo outing, assédio ou discriminação. Ela descreve a relação registrada, não autoriza concluir orientação sexual.
- **Renda — privacidade econômica:** V6531 é rendimento domiciliar per capita, não salário individual. Pode revelar vulnerabilidade econômica e ser usado em golpes ou discriminação de crédito. Renda não está no rol de dados sensíveis do art. 5º, II, da LGPD, mas continua sendo dado pessoal quando ligada a pessoa identificada ou identificável.

## 5. Conclusão e limites

Os resultados indicam que microdados censitários públicos podem manter riscos de unicidade e de inferência de atributos, mesmo sem identificadores diretos. No arquivo amostral analisado, a combinação de quase-identificadores produziu muitos perfis únicos. A rodada complementar sem cor/raça nos QIs encontrou grupos homogêneos para cor/raça, religião e respostas funcionais.

Isso representa um **alerta condicional**: conhecer os atributos do perfil pode facilitar a inferência de uma característica sensível. O estudo não demonstrou que uma pessoa possa ser identificada. Não houve batimento com fontes externas, identificação de registros ou avaliação de um ataque real. A comparação exploratória de κ individual não reproduz a validação individual do artigo e não deve ser usada, sozinha, para afirmar que o modelo falhou ou para estimar o risco de um registro específico. As conclusões se limitam ao arquivo amostral do RS de 2010 e às variáveis analisadas.

### Limitações que devem acompanhar a entrega

- **Arquivo de referência:** é uma amostra de pessoas do RS, não o universo completo do Censo.
- **Separação das análises:** o CorrectMatch de seis QIs inclui raça; a rodada sem raça foi contagem exata, não ajuste de cópula.
- **κ individual:** os valores estimados e empíricos diferiram, mas a comparação foi exploratória: alvos vieram da amostra de ajuste e o comparador foi 1/frequência no arquivo fixo. Ela não reproduz a validação individual do artigo, que usa alvos independentes e unicidade observada. Não permite concluir, sozinha, que o modelo esteja mal calibrado.
- **Escopo do artigo:** ADULT/UCI é uma das bases do artigo. Esta entrega reproduz parte do experimento, com quatro atributos e dez amostras de ajuste de 1%; não repete todas as bases e configurações dos autores.
- **Dados ausentes:** vazios nos QIs foram tratados como categoria 0 no experimento; valores ignorados/ausentes dos atributos foram excluídos da análise de homogeneidade.

## Referências

1. Rocher, Luc; Hendrickx, Julien M.; de Montjoye, Yves-Alexandre. “Estimating the Success of Re-identifications in Incomplete Datasets Using Generative Models.” *Nature Communications* 10 (2019): 3069. [doi:10.1038/s41467-019-10933-3](https://doi.org/10.1038/s41467-019-10933-3).
2. Imperial College London. [CorrectMatch.jl](https://github.com/imperial-aisp/CorrectMatch.jl), versão 1.4.1; [pycorrectmatch](https://github.com/imperial-aisp/pycorrectmatch).
3. IBGE. [Censo Demográfico 2010: Microdados](https://www.ibge.gov.br/estatisticas/sociais/populacao/9662-censo-demografico-2010.html?edicao=9748&t=microdados).
4. Bianchini, Zélia Magalhães. “Sigilo das informações individualizadas no IBGE.” In *40 Anos da Unidade de Métodos Estatísticos do IBGE: Alguns Passos*. Rio de Janeiro: IBGE, 2017. [Publicação institucional](https://www.ibge.gov.br/biblioteca/visualizacao/livros/liv101284.pdf).
5. IBGE. *Censo Demográfico 2010, Anexo 17.6: Diagrama e Dicionário de Dados da Base Conjunto Amostra*. [Dicionário de variáveis](https://ftp.ibge.gov.br/Censos/Censo_Demografico_2010/metodologia/anexos/anexo17_6.pdf).
6. UCI Machine Learning Repository. [Adult](https://archive.ics.uci.edu/dataset/2/adult).
7. Brasil. Lei nº 13.709/2018 (LGPD), arts. 5º, I–II, e 11, § 1º. [Texto oficial](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm).
