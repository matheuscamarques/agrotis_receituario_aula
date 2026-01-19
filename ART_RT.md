# 📋 ART e RT - Padrões de Responsabilidade Técnica

## O que foi adicionado?

Implementação de padrões de **ART (Anotação de Responsabilidade Técnica)** e **RT (Responsável Técnico)** no projeto Agrotis, seguindo normas brasileiras de regulação agrícola.

---

## 🔷 RT - Responsável Técnico

### Conceito

O **Responsável Técnico (RT)** é o profissional qualificado (Engenheiro Agrônomo ou Engenheiro Florestal) que assina a ART e é responsável legal pela receita técnica.

### Estrutura

```elixir
defstruct [:nome, :numero_crea, :profissao, :email, :data_assinatura]
```

### Exemplo

```elixir
alias Agrotis.Receita.ResponsavelTecnico

rt = ResponsavelTecnico.novo(
  "Dr. Carlos Silva",
  "45678/CREA-PR",
  "Engenheiro Agrônomo",
  "carlos@agrotis.com"
)
```

---

## 🔷 ART - Anotação de Responsabilidade Técnica

### Conceito

A **ART** é o registro formal da responsabilidade técnica, conforme exigido pela Lei Federal nº 6.894/1980 (Agrotóxicos) e normas do MAPA.

### Validações Implementadas

#### 1️⃣ Validação de Profissão
- ✅ Engenheiro Agrônomo
- ✅ Engenheiro Florestal
- ✅ Engenheiro Agrônomo/Florestal
- ❌ Outras profissões

#### 2️⃣ Validação de CREA
Formato esperado: `XXXXX/CREA-UF`

Exemplo válido: `45678/CREA-PR`

#### 3️⃣ Validação de Data
A data da assinatura não pode ser no futuro

#### 4️⃣ Validação de Cultura x Profissão
- **Eng. Agrônomo**: Pode supervisionar qualquer cultura
- **Eng. Florestal**: Apenas culturas florestais (Eucalipto, Pinus, etc.)

### Exemplo

```elixir
receita = Emissor.nova_receita(100)
          |> Emissor.definir_cultura("Soja")
          |> Emissor.validar_uf("PR")

rt = ResponsavelTecnico.novo(
  "Dr. Carlos",
  "45678/CREA-PR",
  "Engenheiro Agrônomo"
)

case ResponsavelTecnico.validar_art(receita, rt) do
  {:ok, msg} -> IO.puts("✅ #{msg}")
  {:erro, msg} -> IO.puts("❌ #{msg}")
end
```

---

## 🎯 Avaliação de Riscos (Risk Assessment)

O módulo também implementa avaliação automática de riscos técnicos:

### Riscos Detectados

1. **Produtos Proibidos por Região**
   - Paraquat_X em RS, SC, PR

2. **Culturas Críticas**
   - Soja + Ferrugem Asiática em RS

3. **Estados Não Validados**
   - Estados fora da rede de assistência técnica

4. **Intervalo de Segurança**
   - Verificação de requisitos específicos por tipo de inseticida

### Exemplo

```elixir
receita = Emissor.nova_receita(300)
          |> Emissor.prescrever_solucao("Paraquat_X")
          |> Emissor.validar_uf("RS")

rt = ResponsavelTecnico.novo("Dr. Silva", "45678/CREA-RS", "Engenheiro Agrônomo")

case ResponsavelTecnico.avaliar_riscos(receita, rt) do
  {:ok, msg} -> IO.puts("✅ #{msg}")
  {:aviso, msg} -> IO.puts("⚠️  #{msg}")
end

# Resultado: {:aviso, "Riscos identificados: Paraquat_X proibido em RS desde 2020"}
```

---

## 📝 Padrões de Pattern Matching Utilizados

### 1️⃣ Multi-cláusula com Guards

```elixir
def supervisionar_com_validacao(%{solucao: "Paraquat_X"}, _responsavel) do
  {:erro, "Paraquat_X não pode ser supervisionado"}
end

def supervisionar_com_validacao(
  %{cultura: "Eucalipto"} = receita,
  %{profissao: "Engenheiro Florestal"} = responsavel
) do
  {:ok, receita}
end
```

### 2️⃣ Desestruturação com is_map

```elixir
def validar_art(receita, rt) when is_map(rt) do
  # Validações...
end
```

### 3️⃣ Tuple Matching para Riscos

```elixir
riscos
|> Enum.filter(&is_tuple/1)
|> Enum.filter(&(elem(&1, 0) == :risco))
```

---

## 🧪 Testes

### Arquivo: `test/agrotis_responsavel_tecnico_test.exs`

Testes para:
- ✅ Criação de RT
- ✅ Validação de profissão
- ✅ Validação de CREA
- ✅ Validação de cultura
- ✅ Avaliação de riscos

### Arquivo: `test/agrotis_art_rt_test.exs`

Testes para:
- ✅ Classificação de risco
- ✅ Supervisão com validações
- ✅ Auditoria e histórico

---

## 🚀 Exercícios Avançados

Veja [lib/agrotis/exercicios/art_rt.ex](lib/agrotis/exercicios/art_rt.ex) para:

### 🔴 Exercício ART.1
Criar e validar Responsáveis Técnicos em diferentes contextos

### 🔴 Exercício ART.2
Classificar receitas por nível de risco (BAIXO, MÉDIO, ALTO)

### 🔴 Exercício ART.3
Supervisionar receitas com validações multi-cláusula

### 🔴 Exercício ART.4
Rastrear auditoria técnica com histórico de alterações

---

## 📚 Referência Normativa

- **Lei Federal nº 6.894/1980** - Regulamenta agrotóxicos
- **Resolução MAPA nº 344/2023** - Inspeção em propriedades
- **CREA** - Conselho Regional de Engenharia e Agronomia
- **MAPA** - Ministério da Agricultura e Pecuária

---

## 💡 Como Executar

```bash
# Rodar testes
mix test

# Executar exercícios
iex -S mix
iex> Agrotis.Exercicios.ART_RT.executar_todos()

# Gerar relatório de ART
iex> Agrotis.Exercicios.ART_RT.RelatorioART.novo(receita) 
```

---

## ✨ Conclusão

A implementação de ART e RT demonstra como **Pattern Matching** pode ser usado para:
- ✅ Validações complexas multi-critério
- ✅ Conformidade regulatória
- ✅ Rastreabilidade técnica
- ✅ Auditoria e compliance

Todos esses requisitos são implementados com segurança através de desestruturação, type checking e pattern matching.
