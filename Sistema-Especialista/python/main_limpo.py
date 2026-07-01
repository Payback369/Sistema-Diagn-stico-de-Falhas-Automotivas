# =====================================================================
# Sistema Especialista para Diagnóstico de Falhas Automotivas
# Paradigma: Orientação a Objetos (Python)
# Equipe: Diele Ilana, Maria Eduarda, Matheus Macário, Rian Emmanoel
# =====================================================================


class Componente:
    def __init__(self, nome, diagnostico, sintomas_esperados):
        self.nome = nome
        self.diagnostico = diagnostico
        self.sintomas_esperados = set(sintomas_esperados)
        self.tipo_sistema = "Geral"

    def verificar_falha(self, sintomas_observados):
        return self.sintomas_esperados.issubset(set(sintomas_observados))

class ComponenteEletrico(Componente):
    def __init__(self, nome, diagnostico, sintomas_esperados):
        super().__init__(nome, diagnostico, sintomas_esperados)
        self.tipo_sistema = "Elétrico"

class ComponenteMecanico(Componente):
    def __init__(self, nome, diagnostico, sintomas_esperados):
        super().__init__(nome, diagnostico, sintomas_esperados)
        self.tipo_sistema = "Mecânico"

class ComponenteEletronico(Componente):
    def __init__(self, nome, diagnostico, sintomas_esperados):
        super().__init__(nome, diagnostico, sintomas_esperados)
        self.tipo_sistema = "Eletrônico"


class Falha:
    def __init__(self, componente, diagnostico):
        self.componente = componente
        self.diagnostico = diagnostico

    def __str__(self):
        return f"[{self.componente.tipo_sistema}] Peça: {self.componente.nome} | Diagnóstico: {self.diagnostico}"


class Carro:
    def __init__(self):
        self.componentes = {}

    def registrar_componente(self, id_regra, componente):
        self.componentes[id_regra] = componente

    def diagnosticar(self, sintomas_observados):
        falhas_encontradas = []
        for _, comp in self.componentes.items():
            if comp.verificar_falha(sintomas_observados):
                falhas_encontradas.append(Falha(comp, comp.diagnostico))
        return falhas_encontradas


if __name__ == "__main__":

    meu_carro = Carro()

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

    def imprimir_resultado(teste_num, sintomas):
        print(f"--- Teste {teste_num} ---")
        print(f"Sintomas: {sintomas}")
        resultados = meu_carro.diagnosticar(sintomas)
        if not resultados:
            print("Resultado: Falha desconhecida ou sintomas insuficientes.\n")
        else:
            for falha in resultados:
                print(f"Resultado: {falha}")
            print()

    imprimir_resultado(1, ["motor_nao_liga", "luz_bateria_acesa"])
    imprimir_resultado(2, ["consumo_alto", "luz_injecao_acesa", "fumaca_preta"])
    imprimir_resultado(3, ["pneu_furado"])
