# =====================================================================
# Sistema Especialista para Diagnóstico de Falhas Automotivas
# Paradigma: Orientação a Objetos (Python)
# Equipe: Diele Ilana Coelho Cantanhede, Maria Eduarda Pereira Lima,
#         Matheus Macário Sousa e Rian Emmanoel Santos Bastos.
#
# DECISÃO DE PARADIGMA:
# Escolhemos Python com OO porque o domínio do problema (veículo com
# componentes que podem falhar) se mapeia naturalmente para objetos
# com estado (nome, sintomas) e comportamento (verificar se está falhando).
# A principal vantagem é a modelagem intuitiva do domínio.
# A principal desvantagem é que o motor de inferência (a lógica de busca)
# precisa ser construído manualmente — diferente do Prolog, onde ele é nativo.
# =====================================================================


# =====================================================================
# MODELAGEM DE COMPONENTES — HERANÇA
# =====================================================================
# Optamos por uma hierarquia de classes para representar os tipos de
# componentes do veículo (Elétrico, Mecânico, Eletrônico).
#
# POR QUE HERANÇA?
# O enunciado pede modelar com herança para representar sistemas distintos.
# As subclasses herdam toda a lógica de verificação de falha da classe base
# e apenas especializam o atributo 'tipo_sistema'. Na prática, a herança
# aqui adiciona pouca funcionalidade real — um dicionário simples resolveria
# o mesmo problema — mas demonstra o mecanismo de especialização da OO.
#
# O QUE SE GANHA: clareza na organização (cada tipo de componente é uma
# classe explícita), facilidade de extensão futura (se cada tipo precisasse
# de lógica própria, bastaria sobrescrever métodos).
#
# O QUE SE PERDE: verbosidade. São 4 classes (base + 3 subclasses) para
# representar algo que difere apenas por uma string. Em Prolog e Lisp,
# essa distinção não existe — é apenas um dado na regra.
# =====================================================================

class Componente:
    """
    Classe base que representa uma peça do veículo.
    Encapsula o nome, o diagnóstico associado e os sintomas que indicam falha.
    """

    def __init__(self, nome, diagnostico, sintomas_esperados):
        self.nome = nome
        self.diagnostico = diagnostico

        # DECISÃO: usamos set (conjunto) em vez de list para os sintomas.
        # Isso permite usar issubset() para verificar se todos os sintomas
        # esperados estão presentes nos observados — uma operação matemática
        # de subconjunto, O(n), em vez de múltiplos loops aninhados.
        self.sintomas_esperados = set(sintomas_esperados)
        self.tipo_sistema = "Geral"

    def verificar_falha(self, sintomas_observados):
        """
        ENCAPSULAMENTO: o próprio componente sabe dizer se está falhando.
        Nenhuma lógica externa precisa conhecer os sintomas internos.

        Retorna True se TODOS os sintomas esperados deste componente
        estiverem presentes na lista de sintomas observados.

        COMPARAÇÃO COM OUTROS PARADIGMAS:
        - Em Prolog, essa verificação é feita por member/2 dentro de cada
          regra, sem precisar de um método explícito.
        - Em Lisp, a função subconjunto-p faz o mesmo papel, mas por
          recursão sobre listas, sem mutar nenhuma variável.
        """
        return self.sintomas_esperados.issubset(set(sintomas_observados))


# Subclasses: especializam apenas o tipo do sistema.
# O construtor chama super().__init__() para reaproveitar toda a lógica
# da classe base (herança), e altera apenas tipo_sistema.

class ComponenteEletrico(Componente):
    """Componentes do sistema elétrico: bateria, alternador, velas, motor de arranque."""
    def __init__(self, nome, diagnostico, sintomas_esperados):
        super().__init__(nome, diagnostico, sintomas_esperados)
        self.tipo_sistema = "Elétrico"

class ComponenteMecanico(Componente):
    """Componentes mecânicos: radiador, bomba d'água, motor, transmissão."""
    def __init__(self, nome, diagnostico, sintomas_esperados):
        super().__init__(nome, diagnostico, sintomas_esperados)
        self.tipo_sistema = "Mecânico"

class ComponenteEletronico(Componente):
    """Componentes eletrônicos: sistema de injeção."""
    def __init__(self, nome, diagnostico, sintomas_esperados):
        super().__init__(nome, diagnostico, sintomas_esperados)
        self.tipo_sistema = "Eletrônico"


# =====================================================================
# MODELAGEM DA FALHA — RESULTADO DO DIAGNÓSTICO
# =====================================================================
# A classe Falha encapsula o resultado de um diagnóstico encontrado.
# Ela associa o componente identificado ao diagnóstico correspondente.
#
# POR QUE UMA CLASSE SEPARADA?
# Separa a representação do resultado da lógica de busca. O método __str__
# formata a saída sem que a classe Carro precise saber como exibir resultados.
# Isso segue o princípio de responsabilidade única da OO.
# =====================================================================

class Falha:
    """Representa o resultado de um diagnóstico encontrado."""

    def __init__(self, componente, diagnostico):
        self.componente = componente
        self.diagnostico = diagnostico

    def __str__(self):
        return f"[{self.componente.tipo_sistema}] Peça: {self.componente.nome} | Diagnóstico: {self.diagnostico}"


# =====================================================================
# MODELAGEM DO VEÍCULO — O MOTOR DE INFERÊNCIA OO
# =====================================================================
# A classe Carro armazena todos os componentes e executa o diagnóstico.
# Ela funciona como o "motor de inferência" no paradigma OO.
#
# DIFERENÇA FUNDAMENTAL EM RELAÇÃO AO PROLOG:
# Aqui o motor de inferência é MANUAL — um loop for percorre todos os
# componentes, testa cada um e acumula os resultados. Em Prolog, o motor
# de inferência é NATIVO — o backtracking da linguagem faz essa busca
# automaticamente, sem loop, sem acumulador.
#
# DIFERENÇA EM RELAÇÃO AO LISP:
# Em Lisp, a busca é feita por recursão estrutural sobre uma lista de
# regras. Aqui, iteramos sobre um dicionário com for. O resultado é
# equivalente, mas o mecanismo é imperativo (mutamos a lista
# falhas_encontradas com append), enquanto em Lisp a lista é construída
# de forma imutável com cons.
# =====================================================================

class Carro:
    """Representa o veículo, armazena seus componentes e gerencia os diagnósticos."""

    def __init__(self):
        # DECISÃO: usamos um dicionário (chave-ID → componente) em vez de lista.
        # Isso permite acesso direto por identificador (O(1)) e garante que cada
        # regra tenha um ID único. Em uma versão mais complexa, poderíamos buscar
        # componentes específicos por ID sem percorrer toda a coleção.
        self.componentes = {}

    def registrar_componente(self, id_regra, componente):
        """
        Adiciona um componente ao mapeamento interno do carro.
        Equivale a "adicionar uma regra à base de conhecimento" —
        em Prolog, isso seria simplesmente adicionar um novo predicado;
        em Lisp, adicionar uma nova entrada na lista *base-regras*.
        """
        self.componentes[id_regra] = componente

    def diagnosticar(self, sintomas_observados):
        """
        Motor de inferência OO: percorre todos os componentes registrados
        e retorna uma lista com todas as falhas cujos sintomas casam.

        POLIMORFISMO: o loop chama verificar_falha() da mesma forma para
        qualquer tipo de componente (Elétrico, Mecânico, Eletrônico).
        O Python resolve qual implementação chamar com base no tipo real
        do objeto — embora neste caso todas as subclasses usem a mesma
        implementação herdada da classe base.

        NOTA SOBRE O RETORNO:
        Quando nenhum sintoma casa, este método retorna uma lista VAZIA ([]).
        Diferentemente de Prolog e Lisp, que retornam uma mensagem estruturada
        de "Falha desconhecida", aqui delegamos essa responsabilidade para a
        camada de apresentação (função imprimir_resultado). Essa separação
        entre lógica de negócio e apresentação é idiomática da OO.
        """
        falhas_encontradas = []

        # Itera sobre todos os componentes, delegando a cada um a verificação
        for _, comp in self.componentes.items():
            if comp.verificar_falha(sintomas_observados):
                falhas_encontradas.append(Falha(comp, comp.diagnostico))

        return falhas_encontradas


# =====================================================================
# INICIALIZAÇÃO DA BASE DE CONHECIMENTO E TESTES
# =====================================================================
# Aqui instanciamos o carro e registramos as 10 regras de diagnóstico.
# Cada regra é um objeto Componente com seus sintomas esperados.
#
# COMPARAÇÃO: em Prolog, cada regra é um predicado de 3 linhas.
# Em Lisp, cada regra é uma sub-lista de 3 elementos.
# Aqui, cada regra exige instanciar a subclasse correta e chamar
# registrar_componente() — mais verboso, mas explícito sobre o tipo
# de cada componente (Elétrico, Mecânico, Eletrônico).
# =====================================================================
if __name__ == "__main__":

    meu_carro = Carro()

    # BASE DE CONHECIMENTO — 10 regras de diagnóstico
    # Formato: registrar_componente(id, TipoComponente(nome, diagnostico, [sintomas]))
    meu_carro.registrar_componente("regra1",  ComponenteEletrico("Bateria", "bateria_descarregada", ["motor_nao_liga", "luz_bateria_acesa"]))
    meu_carro.registrar_componente("regra2",  ComponenteEletrico("Motor de arranque", "motor_de_arranque_defeituoso", ["motor_nao_liga", "partida_fraca"]))
    meu_carro.registrar_componente("regra3",  ComponenteEletrico("Alternador", "alternador_com_defeito", ["luz_bateria_acesa", "carro_desliga_em_movimento"]))
    meu_carro.registrar_componente("regra4",  ComponenteMecanico("Radiador", "falha_no_radiador", ["superaquecimento", "vazamento_de_liquido"]))
    meu_carro.registrar_componente("regra5",  ComponenteMecanico("Bomba d'água", "falha_na_bomba_dagua", ["superaquecimento", "nivel_baixo_de_liquido"]))
    meu_carro.registrar_componente("regra6",  ComponenteMecanico("Motor", "desgaste_do_motor", ["ruido_metalico", "perda_de_potencia"]))
    meu_carro.registrar_componente("regra7",  ComponenteEletronico("Sistema de injeção", "falha_na_injecao", ["luz_injecao_acesa", "consumo_alto"]))
    meu_carro.registrar_componente("regra8",  ComponenteEletrico("Velas", "velas_desgastadas", ["dificuldade_na_partida", "consumo_alto"]))
    meu_carro.registrar_componente("regra9",  ComponenteEletronico("Sistema de injeção", "mistura_rica", ["fumaca_preta", "consumo_alto"]))
    meu_carro.registrar_componente("regra10", ComponenteMecanico("Transmissão", "problema_na_transmissao", ["vibracao_excessiva", "perda_de_potencia"]))


    # =====================================================================
    # FUNÇÃO DE TESTE E EXIBIÇÃO
    # =====================================================================
    # Aqui tratamos o caso de "falha desconhecida" na camada de apresentação.
    # Em Prolog e Lisp, essa mensagem é retornada pela própria função de
    # diagnóstico. Aqui, o método diagnosticar() retorna lista vazia e
    # a decisão de exibir uma mensagem fica com quem consome o resultado.
    # =====================================================================

    def imprimir_resultado(teste_num, sintomas):
        """Executa o diagnóstico e formata a saída para os testes."""
        print(f"--- Teste {teste_num} ---")
        print(f"Sintomas: {sintomas}")
        resultados = meu_carro.diagnosticar(sintomas)

        if not resultados:
            print("Resultado: Falha desconhecida ou sintomas insuficientes.\n")
        else:
            for falha in resultados:
                print(f"Resultado: {falha}")
            print()

    # CENÁRIOS DE TESTE — idênticos nas 3 versões (Python, Prolog, Lisp)
    # para garantir equivalência funcional.

    # Teste 1: dois sintomas casam com exatamente uma regra (bateria)
    imprimir_resultado(1, ["motor_nao_liga", "luz_bateria_acesa"])

    # Teste 2: três sintomas casam com DUAS regras simultaneamente
    # (falha_na_injecao + mistura_rica) — valida múltiplos diagnósticos
    imprimir_resultado(2, ["consumo_alto", "luz_injecao_acesa", "fumaca_preta"])

    # Teste 3: sintoma inexistente na base — nenhuma regra casa
    imprimir_resultado(3, ["pneu_furado"])
