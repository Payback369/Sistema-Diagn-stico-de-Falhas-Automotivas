;;;; =====================================================================
;;;; Sistema Especialista para Diagnóstico de Falhas Automotivas
;;;; Paradigma: Funcional (Common Lisp)
;;;; Equipe: Diele Ilana Coelho Cantanhede, Maria Eduarda Pereira Lima,
;;;;         Matheus Macário Sousa e Rian Emmanoel Santos Bastos.
;;;;
;;;; DECISÃO DE PARADIGMA:
;;;; Escolhemos Common Lisp para representar o paradigma funcional puro.
;;;; A principal vantagem é a IMUTABILIDADE: nenhuma variável é modificada
;;;; durante a execução. A base de regras entra como dado, o diagnóstico
;;;; sai como dado novo — nada muda no meio.
;;;; A principal desvantagem é a sintaxe baseada em parênteses e a
;;;; navegação com car/cdr, que exige adaptação significativa.
;;;;
;;;; COMPARAÇÃO COM PYTHON:
;;;; Em Python, o diagnóstico usa um loop for que MUTA uma lista
;;;; (falhas_encontradas.append). Aqui, a lista de resultados é construída
;;;; incrementalmente com cons — sem mutação, sem efeito colateral.
;;;; Python precisa de classes, construtores e registro de componentes.
;;;; Aqui, a base inteira é uma lista de listas e a busca é uma função.
;;;; Resultado: 73 linhas (Lisp) vs 115 linhas (Python).
;;;;
;;;; COMPARAÇÃO COM PROLOG:
;;;; Em Prolog, o motor de inferência é nativo (backtracking).
;;;; Aqui, precisamos construir a busca manualmente por recursão.
;;;; Porém, diferente do Python (que usa loop imperativo), a recursão
;;;; do Lisp é estrutural e sem efeitos colaterais — mais próxima
;;;; da filosofia declarativa do Prolog do que do loop do Python.
;;;; =====================================================================


;;;; =====================================================================
;;;; BASE DE CONHECIMENTO — LISTA DE REGRAS IMUTÁVEL
;;;; =====================================================================
;;;; Toda a base de conhecimento é uma ÚNICA estrutura de dados: uma lista
;;;; de listas. Cada sub-lista contém:
;;;;   ((sintoma1 sintoma2) diagnostico "Componente")
;;;;
;;;; POR QUE UMA LISTA DE LISTAS (e não classes ou predicados)?
;;;; No paradigma funcional, dados são a estrutura central. Não existem
;;;; objetos com comportamento (como na OO) nem predicados com unificação
;;;; (como no Prolog). A base de regras é apenas DADO — imutável, puro,
;;;; sem método, sem estado. As funções operam SOBRE esse dado.
;;;;
;;;; O QUE SE GANHA: a base nunca é alterada durante a execução. Podemos
;;;; fazer múltiplas consultas sobre a mesma base com garantia de que
;;;; nenhuma chamada anterior a corrompeu. Essa previsibilidade é a
;;;; principal força do paradigma funcional.
;;;;
;;;; O QUE SE PERDE: não há tipagem de componentes (Elétrico, Mecânico)
;;;; nem hierarquia de classes. Não há motor de inferência nativo como
;;;; no Prolog — precisamos construir a busca com recursão.
;;;;
;;;; NOTA: defparameter define uma variável global especial (convenção
;;;; de asteriscos *nome*). Em Lisp, variáveis globais são aceitáveis
;;;; quando representam dados constantes como esta base de regras.
;;;; =====================================================================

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


;;;; =====================================================================
;;;; VERIFICAÇÃO DE SUBCONJUNTO — RECURSÃO PURA
;;;; =====================================================================
;;;; Esta função verifica se TODOS os sintomas requeridos por uma regra
;;;; estão presentes na lista de sintomas informados pelo usuário.
;;;;
;;;; É o equivalente funcional de:
;;;;   - Python: set.issubset() — mas aqui implementado por recursão
;;;;     em vez de usar uma estrutura de dados nativa.
;;;;   - Prolog: os dois member/2 dentro de cada regra — mas aqui
;;;;     generalizado para qualquer quantidade de sintomas.
;;;;
;;;; POR QUE RECURSÃO (e não um loop)?
;;;; Em Lisp funcional puro, não existe loop com mutação de estado.
;;;; A recursão com car/cdr é o mecanismo idiomático para percorrer
;;;; listas: pega o primeiro elemento (car), processa, e chama a si
;;;; mesma com o restante da lista (cdr).
;;;;
;;;; GLOSSÁRIO car/cdr:
;;;;   car  = primeiro elemento da lista
;;;;   cdr  = restante da lista (tudo menos o primeiro)
;;;; =====================================================================

(defun subconjunto-p (requeridos informados)
  "Retorna t se todos os elementos de REQUERIDOS estão em INFORMADOS."
  (cond
    ;; Condição de SUCESSO: todos os sintomas requeridos já foram
    ;; verificados (a lista esvaziou). Retorna t (verdadeiro).
    ((null requeridos) t)

    ;; Passo recursivo: pega o primeiro sintoma requerido (car).
    ;; Se ele está na lista de informados (member), faz recursão
    ;; com o restante dos requeridos (cdr).
    ((member (car requeridos) informados)
     (subconjunto-p (cdr requeridos) informados))

    ;; Se o sintoma NÃO está em informados, a regra não casa.
    ;; Retorna nil (falso) imediatamente — sem processar o restante.
    (t nil)))


;;;; =====================================================================
;;;; FILTRAGEM DE DIAGNÓSTICOS — O MOTOR DE INFERÊNCIA FUNCIONAL
;;;; =====================================================================
;;;; Esta função percorre a base de regras e retorna APENAS as regras
;;;; cujos sintomas casam com os informados pelo usuário.
;;;;
;;;; É o equivalente funcional de:
;;;;   - Python: o loop for dentro de diagnosticar() que percorre
;;;;     componentes e acumula falhas com append.
;;;;   - Prolog: o findall/3 que usa backtracking para coletar
;;;;     todas as soluções.
;;;;
;;;; DIFERENÇA FUNDAMENTAL:
;;;; Em Python, a lista falhas_encontradas é MUTADA a cada iteração
;;;; (append modifica a lista). Aqui, cons CRIA uma nova lista a cada
;;;; passo da recursão — a lista anterior nunca é alterada. Essa é a
;;;; essência da imutabilidade funcional.
;;;;
;;;; GLOSSÁRIO car/cdr compostos:
;;;;   caar = (car (car x)) = 1º elemento do 1º elemento (os sintomas da regra)
;;;;   cdar = (cdr (car x)) = restante do 1º elemento (diagnóstico + peça)
;;;;   cdr  = restante da lista (próximas regras)
;;;; =====================================================================

(defun filtrar-diagnosticos (sintomas regras)
  "Filtra as regras cuja lista de sintomas é subconjunto dos sintomas informados."
  (cond
    ;; Condição de parada: não há mais regras para verificar.
    ;; Retorna nil (lista vazia) — base da construção recursiva.
    ((null regras) nil)

    ;; Se os sintomas da regra atual (caar) casam com os informados:
    ;; - cdar extrai o diagnóstico e o componente (sem os sintomas)
    ;; - cons anexa esse resultado à recursão sobre as regras restantes
    ;; NOTA: cons não modifica nenhuma lista — cria uma NOVA lista
    ;; combinando o resultado atual com os resultados futuros.
    ((subconjunto-p (caar regras) sintomas)
     (cons (cdar regras)
           (filtrar-diagnosticos sintomas (cdr regras))))

    ;; Se a regra não casou: ignora e avança para a próxima (cdr).
    ;; Não há else/elif — o cond tenta cada condição em ordem.
    (t (filtrar-diagnosticos sintomas (cdr regras)))))


;;;; =====================================================================
;;;; FUNÇÃO DE INTERFACE — PONTO DE ENTRADA DO SISTEMA
;;;; =====================================================================
;;;; diagnosticar é a função que o usuário chama. Ela encapsula a lógica
;;;; de filtragem e trata o caso de nenhuma regra casar.
;;;;
;;;; TRATAMENTO DE "FALHA DESCONHECIDA":
;;;; Assim como no Prolog (e diferente do Python), a mensagem de "falha
;;;; desconhecida" é retornada pela própria função de diagnóstico.
;;;; O contrato é: diagnosticar SEMPRE retorna pelo menos um resultado.
;;;; Em Python, diagnosticar() retorna lista vazia e delega a mensagem
;;;; para a camada de impressão — uma decisão de design diferente que
;;;; reflete a separação OO entre lógica e apresentação.
;;;;
;;;; let cria uma variável LOCAL imutável (resultados) que existe
;;;; apenas dentro do escopo desta função.
;;;; =====================================================================

(defun diagnosticar (sintomas)
  "Recebe uma lista de sintomas e retorna os diagnósticos encontrados."
  (let ((resultados (filtrar-diagnosticos sintomas *base-regras*)))
    (if (null resultados)
        '(("Falha desconhecida ou sintomas insuficientes." "Nenhuma peca especifica"))
        resultados)))


;;;; =====================================================================
;;;; CENÁRIOS DE TESTE
;;;; =====================================================================
;;;; Os três cenários são idênticos aos usados em Python e Prolog
;;;; para garantir equivalência funcional entre as implementações.
;;;; =====================================================================

;; Teste 1: dois sintomas casam com exatamente uma regra (bateria).
;; Valida correspondência única.
(print (diagnosticar '(motor_nao_liga luz_bateria_acesa)))
;; Saída esperada: ((BATERIA_DESCARREGADA "Bateria"))

;; Teste 2: três sintomas casam com DUAS regras simultaneamente.
;; consumo_alto + luz_injecao_acesa → falha_na_injecao (regra 7)
;; consumo_alto + fumaca_preta → mistura_rica (regra 9)
;; A recursão encontra ambas: na primeira passada, cons adiciona
;; falha_na_injecao; na continuação da recursão, cons adiciona
;; mistura_rica. Resultado final construído sem mutação.
(print (diagnosticar '(consumo_alto luz_injecao_acesa fumaca_preta)))
;; Saída esperada: ((FALHA_NA_INJECAO "Sistema de injecao") (MISTURA_RICA "Sistema de injecao"))

;; Teste 3: sintoma inexistente na base de conhecimento.
;; pneu_furado não aparece em nenhuma regra. subconjunto-p retorna nil
;; para todas as regras. filtrar-diagnosticos retorna nil (lista vazia).
;; diagnosticar detecta a lista vazia e retorna a mensagem estruturada.
(print (diagnosticar '(pneu_furado)))
;; Saída esperada: (("Falha desconhecida ou sintomas insuficientes." "Nenhuma peca especifica"))
