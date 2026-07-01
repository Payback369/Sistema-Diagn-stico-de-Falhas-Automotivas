# Sistema Especialista para Diagnóstico de Falhas Automotivas

**Disciplina:** Laboratório de Programação — 2026/1
**Equipe:** Diele Ilana Coelho Cantanhede · Maria Eduarda Pereira Lima · Matheus Macário Sousa · Rian Emmanoel Santos Bastos
**Opção:** 5 — Sistema Especialista para Diagnóstico de Falhas Automotivas

---

## Descrição

Sistema especialista que recebe sintomas de falhas automotivas e retorna o diagnóstico mais provável e o componente a ser verificado. Implementado em três paradigmas distintos com a mesma base de conhecimento e os mesmos cenários de teste.

## Estrutura do Repositório

```
Sistema-Especialista/
├── python/
│   ├── main.py              # Implementação OO — versão comentada
│   ├── main_limpo.py        # Implementação OO — versão limpa (para compilador online)
│   └── demo.py              # Demo interativa (Streamlit)
├── prolog/
│   ├── diagnostico.pl       # Implementação lógica — versão comentada
│   └── diagnostico_limpo.pl # Implementação lógica — versão limpa
├── lisp/
│   ├── diagnostico.lisp       # Implementação funcional — versão comentada
│   └── diagnostico_limpo.lisp # Implementação funcional — versão limpa
└── README.md
```

> **Duas versões de cada código:** os arquivos principais (`main.py`, `diagnostico.pl`, `diagnostico.lisp`) contêm comentários detalhados explicando decisões de design e comparações entre paradigmas. Os arquivos `_limpo` contêm o mesmo código sem comentários extensos — ideais para colar em compiladores online como OneCompiler ou SWISH.

## Base de Conhecimento (10 regras)

| Sintomas | Diagnóstico | Componente |
|---|---|---|
| motor_nao_liga + luz_bateria_acesa | bateria_descarregada | Bateria |
| motor_nao_liga + partida_fraca | motor_de_arranque_defeituoso | Motor de arranque |
| luz_bateria_acesa + carro_desliga_em_movimento | alternador_com_defeito | Alternador |
| superaquecimento + vazamento_de_liquido | falha_no_radiador | Radiador |
| superaquecimento + nivel_baixo_de_liquido | falha_na_bomba_dagua | Bomba d'água |
| ruido_metalico + perda_de_potencia | desgaste_do_motor | Motor |
| luz_injecao_acesa + consumo_alto | falha_na_injecao | Sistema de injeção |
| dificuldade_na_partida + consumo_alto | velas_desgastadas | Velas |
| fumaca_preta + consumo_alto | mistura_rica | Sistema de injeção |
| vibracao_excessiva + perda_de_potencia | problema_na_transmissao | Transmissão |

## Cenários de Teste

Os três cenários abaixo são executados em todas as implementações para garantir equivalência funcional:

1. **Teste 1:** `[motor_nao_liga, luz_bateria_acesa]` → `bateria_descarregada` (correspondência única)
2. **Teste 2:** `[consumo_alto, luz_injecao_acesa, fumaca_preta]` → `falha_na_injecao` + `mistura_rica` (correspondência múltipla)
3. **Teste 3:** `[pneu_furado]` → falha desconhecida (ausência de correspondência)

---

## Como Executar

### Python (Orientação a Objetos)

**Requisito:** Python 3.8+

```bash
# Execução dos testes no terminal
python python/main.py
```

**Saída esperada:**
```
--- Teste 1 ---
Sintomas: ['motor_nao_liga', 'luz_bateria_acesa']
Resultado: [Elétrico] Peça: Bateria | Diagnóstico: bateria_descarregada

--- Teste 2 ---
Sintomas: ['consumo_alto', 'luz_injecao_acesa', 'fumaca_preta']
Resultado: [Eletrônico] Peça: Sistema de injeção | Diagnóstico: falha_na_injecao
Resultado: [Eletrônico] Peça: Sistema de injeção | Diagnóstico: mistura_rica

--- Teste 3 ---
Sintomas: ['pneu_furado']
Resultado: Falha desconhecida ou sintomas insuficientes.
```

**Demo interativa (opcional):**
```bash
pip install streamlit
streamlit run python/demo.py
```

### SWI-Prolog (Programação Lógica)

**Opção 1 — SWI-Prolog local:**
```bash
swipl prolog/diagnostico.pl
```

**Opção 2 — Online (SWISH):**
1. Acesse [swish.swi-prolog.org](https://swish.swi-prolog.org)
2. Cole o conteúdo de `prolog/diagnostico_limpo.pl` (sem a seção de testes com `:- initialization`)
3. Na área de query, digite:
```prolog
consultar_falhas([motor_nao_liga, luz_bateria_acesa], R).
consultar_falhas([consumo_alto, luz_injecao_acesa, fumaca_preta], R).
consultar_falhas([pneu_furado], R).
```
**Nota:** no SWISH não se usa `?-` antes da query — basta digitar o predicado diretamente.

**Opção 3 — OneCompiler:**
1. Acesse [onecompiler.com/prolog](https://onecompiler.com/prolog)
2. Cole o conteúdo completo de `prolog/diagnostico_limpo.pl`
3. Clique em Run — os testes executam automaticamente via `:- initialization(main)`

**Saída esperada:**
```
Teste 1: [[bateria_descarregada,Bateria]]
Teste 2: [[falha_na_injecao,Sistema de injecao],[mistura_rica,Sistema de injecao]]
Teste 3: [[Falha desconhecida ou sintomas insuficientes,Nenhuma peca especifica]]
```

### Common Lisp (Programação Funcional)

**Opção 1 — SBCL local:**
```bash
sbcl --script lisp/diagnostico.lisp
```

**Opção 2 — Online (OneCompiler):**
1. Acesse [onecompiler.com/commonlisp](https://onecompiler.com/commonlisp)
2. Cole o conteúdo de `lisp/diagnostico_limpo.lisp`
3. Clique em Run

**Saída esperada:**
```
((BATERIA_DESCARREGADA "Bateria"))
((FALHA_NA_INJECAO "Sistema de injecao") (MISTURA_RICA "Sistema de injecao"))
(("Falha desconhecida ou sintomas insuficientes." "Nenhuma peca especifica"))
```
