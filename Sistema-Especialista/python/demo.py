"""
Demo interativa — Sistema Especialista para Diagnóstico de Falhas Automotivas
Paradigma: Orientação a Objetos (Python)
Rodar: streamlit run python/demo.py
"""

import streamlit as st

# =====================================================================
# CLASSES (mesmo código do main.py)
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


# =====================================================================
# BASE DE CONHECIMENTO
# =====================================================================

@st.cache_resource
def criar_carro():
    carro = Carro()
    carro.registrar_componente("regra1",  ComponenteEletrico("Bateria", "bateria_descarregada", ["motor_nao_liga", "luz_bateria_acesa"]))
    carro.registrar_componente("regra2",  ComponenteEletrico("Motor de arranque", "motor_de_arranque_defeituoso", ["motor_nao_liga", "partida_fraca"]))
    carro.registrar_componente("regra3",  ComponenteEletrico("Alternador", "alternador_com_defeito", ["luz_bateria_acesa", "carro_desliga_em_movimento"]))
    carro.registrar_componente("regra4",  ComponenteMecanico("Radiador", "falha_no_radiador", ["superaquecimento", "vazamento_de_liquido"]))
    carro.registrar_componente("regra5",  ComponenteMecanico("Bomba d'água", "falha_na_bomba_dagua", ["superaquecimento", "nivel_baixo_de_liquido"]))
    carro.registrar_componente("regra6",  ComponenteMecanico("Motor", "desgaste_do_motor", ["ruido_metalico", "perda_de_potencia"]))
    carro.registrar_componente("regra7",  ComponenteEletronico("Sistema de injeção", "falha_na_injecao", ["luz_injecao_acesa", "consumo_alto"]))
    carro.registrar_componente("regra8",  ComponenteEletrico("Velas", "velas_desgastadas", ["dificuldade_na_partida", "consumo_alto"]))
    carro.registrar_componente("regra9",  ComponenteEletronico("Sistema de injeção", "mistura_rica", ["fumaca_preta", "consumo_alto"]))
    carro.registrar_componente("regra10", ComponenteMecanico("Transmissão", "problema_na_transmissao", ["vibracao_excessiva", "perda_de_potencia"]))
    return carro


# =====================================================================
# INTERFACE STREAMLIT
# =====================================================================

SINTOMAS_DISPONIVEIS = {
    "Motor não liga":               "motor_nao_liga",
    "Luz da bateria acesa":         "luz_bateria_acesa",
    "Partida fraca":                "partida_fraca",
    "Carro desliga em movimento":   "carro_desliga_em_movimento",
    "Superaquecimento":             "superaquecimento",
    "Vazamento de líquido":         "vazamento_de_liquido",
    "Nível baixo de líquido":       "nivel_baixo_de_liquido",
    "Ruído metálico":               "ruido_metalico",
    "Perda de potência":            "perda_de_potencia",
    "Luz da injeção acesa":         "luz_injecao_acesa",
    "Consumo alto":                 "consumo_alto",
    "Dificuldade na partida":       "dificuldade_na_partida",
    "Fumaça preta":                 "fumaca_preta",
    "Vibração excessiva":           "vibracao_excessiva",
}

st.set_page_config(page_title="Diagnóstico Automotivo", page_icon="🔧", layout="centered")

st.title("🔧 Sistema Especialista")
st.caption("Diagnóstico de Falhas Automotivas — Paradigma OO (Python)")

st.markdown("---")
st.subheader("Selecione os sintomas observados")

selecionados = []
cols = st.columns(2)
for i, (label, valor) in enumerate(SINTOMAS_DISPONIVEIS.items()):
    col = cols[i % 2]
    if col.checkbox(label, key=valor):
        selecionados.append(valor)

st.markdown("---")

if st.button("🔍 Diagnosticar", type="primary", use_container_width=True):
    if not selecionados:
        st.warning("Selecione pelo menos um sintoma.")
    else:
        carro = criar_carro()
        resultados = carro.diagnosticar(selecionados)

        st.subheader("Resultado")

        if not resultados:
            st.error("**Falha desconhecida ou sintomas insuficientes.**\n\nNenhuma regra da base de conhecimento foi satisfeita com os sintomas informados.")
        else:
            for falha in resultados:
                st.success(
                    f"**{falha.diagnostico.replace('_', ' ').title()}**\n\n"
                    f"Peça: {falha.componente.nome}  \n"
                    f"Tipo: {falha.componente.tipo_sistema}"
                )

        with st.expander("Ver sintomas enviados"):
            st.code(str(selecionados), language="python")
