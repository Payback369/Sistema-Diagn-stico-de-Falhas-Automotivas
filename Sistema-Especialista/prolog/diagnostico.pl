% =====================================================================
% Sistema Especialista para Diagnóstico de Falhas Automotivas
% Paradigma: Lógico (SWI-Prolog)
% Equipe: Diele Ilana Coelho Cantanhede, Maria Eduarda Pereira Lima,
%         Matheus Macário Sousa e Rian Emmanoel Santos Bastos.
%
% DECISÃO DE PARADIGMA:
% Escolhemos Prolog porque o problema é essencialmente um sistema de
% regras SE-ENTÃO — exatamente o domínio para o qual Prolog foi projetado.
% A principal vantagem é que o motor de inferência é NATIVO: o mecanismo
% de backtracking percorre todas as regras automaticamente, sem loops,
% sem acumuladores, sem controle de fluxo manual.
% A principal desvantagem é a curva de aprendizado — depuração é menos
% intuitiva e a formatação de saída exige cuidados (ex: apóstrofos).
%
% COMPARAÇÃO COM PYTHON:
% Em Python, precisamos de um loop for + append para percorrer os
% componentes. Aqui, findall/3 delega essa busca ao próprio Prolog.
% O programador declara O QUE quer, não COMO percorrer.
%
% COMPARAÇÃO COM LISP:
% Em Lisp, a busca é feita por recursão manual sobre uma lista de regras.
% Aqui, a recursão é implícita — o backtracking do Prolog faz isso
% internamente sem que o programador escreva nenhuma função recursiva.
% =====================================================================


% =====================================================================
% BASE DE CONHECIMENTO — REGRAS DE INFERÊNCIA
% =====================================================================
% Cada regra é um predicado diagnostico/3 com a estrutura:
%   diagnostico(ListaDeSintomas, Diagnóstico, Componente)
%
% POR QUE PREDICADOS SEPARADOS (e não uma tabela/lista)?
% Em Prolog, cada cláusula de um predicado é uma "regra" que o motor
% de inferência tenta unificar por backtracking. Quando chamamos
% diagnostico(Sintomas, Diag, Peca), o Prolog tenta cada cláusula
% de cima para baixo, e o backtracking encontra TODAS as que casam.
% Não precisamos iterar — a linguagem faz isso nativamente.
%
% POR QUE member/2?
% O predicado member(Elemento, Lista) verifica se Elemento pertence
% à Lista. Usamos dois member/2 por regra porque cada diagnóstico
% exige dois sintomas simultâneos (AND lógico). Se qualquer member
% falhar, a cláusula inteira falha e o Prolog passa para a próxima
% via backtracking.
%
% O QUE SE GANHA: cada regra lê-se quase como linguagem natural.
% "O diagnóstico é bateria_descarregada SE motor_nao_liga está nos
% sintomas E luz_bateria_acesa está nos sintomas."
%
% O QUE SE PERDE: não há tipagem de componentes (Elétrico, Mecânico)
% como no Python. Aqui, o tipo é apenas um átomo na saída, não uma
% estrutura com comportamento associado.
% =====================================================================

% Regra 1: Bateria — sistema elétrico
diagnostico(Sintomas, bateria_descarregada, 'Bateria') :-
    member(motor_nao_liga, Sintomas),
    member(luz_bateria_acesa, Sintomas).

% Regra 2: Motor de arranque — sistema elétrico
diagnostico(Sintomas, motor_de_arranque_defeituoso, 'Motor de arranque') :-
    member(motor_nao_liga, Sintomas),
    member(partida_fraca, Sintomas).

% Regra 3: Alternador — sistema elétrico
diagnostico(Sintomas, alternador_com_defeito, 'Alternador') :-
    member(luz_bateria_acesa, Sintomas),
    member(carro_desliga_em_movimento, Sintomas).

% Regra 4: Radiador — sistema mecânico
diagnostico(Sintomas, falha_no_radiador, 'Radiador') :-
    member(superaquecimento, Sintomas),
    member(vazamento_de_liquido, Sintomas).

% Regra 5: Bomba d'água — sistema mecânico
% NOTA: o apóstrofo em "d'agua" exige escape com aspas duplas ('')
% dentro de átomos entre aspas simples. Essa é uma dificuldade
% prática do Prolog que não existe em Python ou Lisp.
diagnostico(Sintomas, falha_na_bomba_dagua, 'Bomba d''agua') :-
    member(superaquecimento, Sintomas),
    member(nivel_baixo_de_liquido, Sintomas).

% Regra 6: Motor — sistema mecânico
diagnostico(Sintomas, desgaste_do_motor, 'Motor') :-
    member(ruido_metalico, Sintomas),
    member(perda_de_potencia, Sintomas).

% Regra 7: Sistema de injeção — sistema eletrônico
diagnostico(Sintomas, falha_na_injecao, 'Sistema de injecao') :-
    member(luz_injecao_acesa, Sintomas),
    member(consumo_alto, Sintomas).

% Regra 8: Velas — sistema elétrico
diagnostico(Sintomas, velas_desgastadas, 'Velas') :-
    member(dificuldade_na_partida, Sintomas),
    member(consumo_alto, Sintomas).

% Regra 9: Mistura rica — sistema eletrônico
% NOTA: esta regra e a regra 7 compartilham o componente 'Sistema de injecao'.
% No Teste 2, ambas casam simultaneamente — o backtracking encontra as duas.
diagnostico(Sintomas, mistura_rica, 'Sistema de injecao') :-
    member(fumaca_preta, Sintomas),
    member(consumo_alto, Sintomas).

% Regra 10: Transmissão — sistema mecânico
diagnostico(Sintomas, problema_na_transmissao, 'Transmissao') :-
    member(vibracao_excessiva, Sintomas),
    member(perda_de_potencia, Sintomas).


% =====================================================================
% INTERFACE DE CONSULTA — AGRUPAMENTO DE RESULTADOS
% =====================================================================
% O predicado consultar_falhas/2 é a "API" do sistema: recebe uma lista
% de sintomas e retorna todos os diagnósticos encontrados.
%
% POR QUE findall/3?
% findall(Template, Goal, Lista) coleta em Lista todos os valores de
% Template para os quais Goal é verdadeiro. Internamente, o Prolog
% usa backtracking para encontrar TODAS as soluções — sem loop, sem
% acumulador, sem código de iteração escrito pelo programador.
%
% COMPARAÇÃO COM PYTHON:
% Em Python, o equivalente é o loop for dentro de diagnosticar().
% Aqui, findall/3 substitui o loop inteiro em uma única chamada.
%
% COMPARAÇÃO COM LISP:
% Em Lisp, o equivalente é a função filtrar-diagnosticos que percorre
% a base por recursão com car/cdr. Aqui, a recursão é implícita.
%
% TRATAMENTO DE "FALHA DESCONHECIDA":
% Diferente do Python (que retorna lista vazia e trata na impressão),
% aqui encapsulamos a mensagem de "Falha desconhecida" no próprio
% retorno do predicado. O condicional (-> ;) é o if-then-else do Prolog.
% Isso significa que consultar_falhas/2 SEMPRE retorna pelo menos um
% resultado — o contrato é diferente do Python, onde diagnosticar()
% pode retornar []. Essa diferença reflete a filosofia do paradigma
% lógico: o predicado deve ser completo em suas respostas.
% =====================================================================

consultar_falhas(Sintomas, ResultadosFinais) :-
    findall(
        [Diag, Peca],
        diagnostico(Sintomas, Diag, Peca),
        ResultadosEncontrados
    ),
    % Condicional: se nenhuma regra casou, retorna mensagem estruturada
    (   ResultadosEncontrados == []
    ->  ResultadosFinais = [['Falha desconhecida ou sintomas insuficientes', 'Nenhuma peca especifica']]
    ;   ResultadosFinais = ResultadosEncontrados
    ).


% =====================================================================
% EXECUÇÃO DOS TESTES
% =====================================================================
% A diretiva :- initialization(main) faz o Prolog executar main/0
% automaticamente ao carregar o arquivo. Isso permite rodar os testes
% em compiladores online (como o OneCompiler) sem interação manual.
%
% Os três cenários de teste são idênticos aos usados em Python e Lisp
% para garantir equivalência funcional entre as implementações.
% =====================================================================
:- initialization(main).

main :-
    % Teste 1: dois sintomas casam com exatamente uma regra (bateria).
    % Valida o caso simples de correspondência única.
    consultar_falhas([motor_nao_liga, luz_bateria_acesa], Resposta1),
    write('Teste 1: '), write(Resposta1), nl,

    % Teste 2: três sintomas casam com DUAS regras simultaneamente.
    % consumo_alto + luz_injecao_acesa → falha_na_injecao (regra 7)
    % consumo_alto + fumaca_preta → mistura_rica (regra 9)
    % O backtracking encontra ambas automaticamente via findall/3.
    % Em Python, o loop percorre todos os componentes. Em Lisp, a
    % recursão constrói a lista incrementalmente. Aqui, o Prolog
    % resolve internamente sem nenhum código de iteração.
    consultar_falhas([consumo_alto, luz_injecao_acesa, fumaca_preta], Resposta2),
    write('Teste 2: '), write(Resposta2), nl,

    % Teste 3: sintoma inexistente na base de conhecimento.
    % Nenhuma regra possui pneu_furado, então nenhum member/2 unifica.
    % findall/3 retorna lista vazia → condicional ativa a mensagem
    % de "Falha desconhecida".
    consultar_falhas([pneu_furado], Resposta3),
    write('Teste 3: '), write(Resposta3), nl,

    halt. % Encerra o programa após os testes
