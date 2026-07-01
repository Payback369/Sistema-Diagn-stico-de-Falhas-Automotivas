% =====================================================================
% Sistema Especialista para Diagnóstico de Falhas Automotivas
% Paradigma: Lógico (SWI-Prolog)
% Equipe: Diele Ilana, Maria Eduarda, Matheus Macário, Rian Emmanoel
% =====================================================================


% BASE DE CONHECIMENTO — 10 regras de diagnóstico

diagnostico(Sintomas, bateria_descarregada, 'Bateria') :-
    member(motor_nao_liga, Sintomas),
    member(luz_bateria_acesa, Sintomas).

diagnostico(Sintomas, motor_de_arranque_defeituoso, 'Motor de arranque') :-
    member(motor_nao_liga, Sintomas),
    member(partida_fraca, Sintomas).

diagnostico(Sintomas, alternador_com_defeito, 'Alternador') :-
    member(luz_bateria_acesa, Sintomas),
    member(carro_desliga_em_movimento, Sintomas).

diagnostico(Sintomas, falha_no_radiador, 'Radiador') :-
    member(superaquecimento, Sintomas),
    member(vazamento_de_liquido, Sintomas).

diagnostico(Sintomas, falha_na_bomba_dagua, 'Bomba d''agua') :-
    member(superaquecimento, Sintomas),
    member(nivel_baixo_de_liquido, Sintomas).

diagnostico(Sintomas, desgaste_do_motor, 'Motor') :-
    member(ruido_metalico, Sintomas),
    member(perda_de_potencia, Sintomas).

diagnostico(Sintomas, falha_na_injecao, 'Sistema de injecao') :-
    member(luz_injecao_acesa, Sintomas),
    member(consumo_alto, Sintomas).

diagnostico(Sintomas, velas_desgastadas, 'Velas') :-
    member(dificuldade_na_partida, Sintomas),
    member(consumo_alto, Sintomas).

diagnostico(Sintomas, mistura_rica, 'Sistema de injecao') :-
    member(fumaca_preta, Sintomas),
    member(consumo_alto, Sintomas).

diagnostico(Sintomas, problema_na_transmissao, 'Transmissao') :-
    member(vibracao_excessiva, Sintomas),
    member(perda_de_potencia, Sintomas).


% INTERFACE DE CONSULTA

consultar_falhas(Sintomas, ResultadosFinais) :-
    findall(
        [Diag, Peca],
        diagnostico(Sintomas, Diag, Peca),
        ResultadosEncontrados
    ),
    (   ResultadosEncontrados == []
    ->  ResultadosFinais = [['Falha desconhecida ou sintomas insuficientes', 'Nenhuma peca especifica']]
    ;   ResultadosFinais = ResultadosEncontrados
    ).


% TESTES
:- initialization(main).

main :-
    consultar_falhas([motor_nao_liga, luz_bateria_acesa], R1),
    write('Teste 1: '), write(R1), nl,

    consultar_falhas([consumo_alto, luz_injecao_acesa, fumaca_preta], R2),
    write('Teste 2: '), write(R2), nl,

    consultar_falhas([pneu_furado], R3),
    write('Teste 3: '), write(R3), nl,

    halt.
