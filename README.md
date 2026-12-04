# Atividade S3 — CorrectMatch

Materiais finais da análise de unicidade e risco de divulgação em microdados públicos, usando o CorrectMatch no corpus ADULT e no microdado amostral do Censo 2010 do Rio Grande do Sul.

## Arquivos

- `Relatorio_Risco_Unicidade_Censo_CorrectMatch.pdf`: relatório final.
- `Relatorio_Risco_Unicidade_Censo_CorrectMatch.md`: versão Markdown do relatório.
- `Figura_1_Unicidade.png`, `Figura_2_Calibracao.png` e `Figura_3_Homogeneidade.png`: figuras referenciadas no relatório.
- `resultados_repeticoes_correctmatch.csv`: resultados agregados das repetições do experimento.
- `expansao_qis_censo_RS.csv`: contagens agregadas da análise complementar com mais quase-identificadores.

Os microdados individuais não estão incluídos neste repositório. As escolhas metodológicas, limitações e referências estão descritas no relatório.

## Scripts de reprodução

Os scripts em `scripts/` são executores e análises complementares. O ajuste e as estimativas do modelo são chamados da implementação oficial [CorrectMatch.jl](https://github.com/imperial-aisp/CorrectMatch.jl), versão 1.4.1; a cópula não foi reimplementada neste trabalho.

- `scripts/run_repeated_correctmatch.jl`: executa as dez repetições para ADULT e Censo RS, com 4 e 6 QIs.
- `scripts/analyze_sensitive_attributes.py`: calcula as contagens descritivas de homogeneidade dos atributos sensíveis.
- `scripts/exact_candidate_uniqueness.py`: calcula a unicidade exata para configurações de 6 a 9 QIs.

Os arquivos de microdados devem ser obtidos separadamente. Defina `CORRECTMATCH_ADULT_PATH` para `adults.csv` do demo oficial `pycorrectmatch` e `CORRECTMATCH_CENSUS_PATH` para `Amostra_Pessoas_43.txt` antes de executar. `CORRECTMATCH_RESULTS_PATH` pode indicar o caminho do CSV de saída. Os scripts Python imprimem os resultados no terminal.

Para instalar a versão usada do pacote em um ambiente Julia, abra o REPL e execute:

```julia
using Pkg
Pkg.add(Pkg.PackageSpec(url="https://github.com/imperial-aisp/CorrectMatch.jl", rev="v1.4.1"))
```
