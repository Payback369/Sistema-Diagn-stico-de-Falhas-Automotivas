;;;; =====================================================================
;;;; Sistema Especialista para Diagnóstico de Falhas Automotivas
;;;; Paradigma: Funcional (Common Lisp)
;;;; Equipe: Diele Ilana, Maria Eduarda, Matheus Macário, Rian Emmanoel
;;;; =====================================================================


;;; BASE DE CONHECIMENTO

(defparameter *base-regras*
  '(((motor_nao_liga luz_bateria_acesa) bateria_descarregada "Bateria")
    ((motor_nao_liga partida_fraca) motor_de_arranque_defeituoso "Motor de arranque")
    ((luz_bateria_acesa carro_desliga_em_movimento) alternador_com_defeito "Alternador")
    ((superaquecimento vazamento_de_liquido) falha_no_radiador "Radiador")
    ((superaquecimento nivel_baixo_de_liquido) falha_na_bomba_dagua "Bomba d'agua")
    ((ruido_metalico perda_de_potencia) desgaste_do_motor "Motor")
    ((luz_injecao_acesa consumo_alto) falha_na_injecao "Sistema de injecao")
    ((dificuldade_na_partida consumo_alto) velas_desgastadas "Velas")
    ((fumaca_preta consumo_alto) mistura_rica "Sistema de injecao")
    ((vibracao_excessiva perda_de_potencia) problema_na_transmissao "Transmissao")))


;;; VERIFICAÇÃO DE SUBCONJUNTO

(defun subconjunto-p (requeridos informados)
  (cond
    ((null requeridos) t)
    ((member (car requeridos) informados)
     (subconjunto-p (cdr requeridos) informados))
    (t nil)))


;;; FILTRAGEM DE DIAGNÓSTICOS

(defun filtrar-diagnosticos (sintomas regras)
  (cond
    ((null regras) nil)
    ((subconjunto-p (caar regras) sintomas)
     (cons (cdar regras)
           (filtrar-diagnosticos sintomas (cdr regras))))
    (t (filtrar-diagnosticos sintomas (cdr regras)))))


;;; FUNÇÃO DE INTERFACE

(defun diagnosticar (sintomas)
  (let ((resultados (filtrar-diagnosticos sintomas *base-regras*)))
    (if (null resultados)
        '(("Falha desconhecida ou sintomas insuficientes." "Nenhuma peca especifica"))
        resultados)))


;;; TESTES

(print (diagnosticar '(motor_nao_liga luz_bateria_acesa)))
(print (diagnosticar '(consumo_alto luz_injecao_acesa fumaca_preta)))
(print (diagnosticar '(pneu_furado)))
