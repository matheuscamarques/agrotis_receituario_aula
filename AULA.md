# 📚 Guia Completo: Pattern Matching e Imutabilidade em Elixir

> Um estudo prático focado no domínio de Receitas Agronômicas com Agrotis

---

## 📖 Índice

1. [Conceitos Fundamentais](#conceitos-fundamentais)
2. [Parte 1: Structs e Valores Iniciais](#parte-1-structs-e-valores-iniciais)
3. [Parte 2: Imutabilidade na Prática](#parte-2-imutabilidade-na-prática)
4. [Parte 3: Pipeline Operator](#parte-3-pipeline-operator)
5. [Parte 4: Rebinding](#parte-4-rebinding)
6. [Parte 5: Pattern Matching](#parte-5-pattern-matching)
7. [Como Executar](#como-executar)
8. [Exercícios Propostos](#exercícios-propostos)

---

## 🎯 Conceitos Fundamentais

### O que é Imutabilidade?

Em Elixir, **dados nunca mudam**. Quando você "modifica" uma variável, na verdade você está:
1. Criando uma nova cópia dos dados
2. Aplicando a transformação
3. Apontando a variável para a nova cópia

```elixir
# Isso NÃO muta receita1:
receita1 = %Receita{id: 1, cultura: nil}
receita2 = %{receita1 | cultura: "Soja"}

# receita1 continua com cultura: nil
# receita2 tem cultura: "Soja"
```

**Benefícios:**
- ✅ Não há race conditions (múltiplas threads alterando dados simultaneamente)
- ✅ Fácil rastreabilidade e auditoria
- ✅ Testes mais previsíveis e isolados
- ✅ Impossível ter bugs por "estado compartilhado"

### O que é Pattern Matching?

**Pattern Matching** é a capacidade de verificar a estrutura de dados e capturar seus componentes.

```elixir
# Verificando padrões específicos
case receita do
  %Receita{cultura: "Soja"} -> "Receita de Soja"
  %Receita{cultura: "Milho"} -> "Receita de Milho"
  _ -> "Outra cultura"
end
```

---

## Parte 1: Structs e Valores Iniciais

### O que é uma Struct?

Uma **Struct** é uma coleção de campos com tipos definidos.

```elixir
defstruct [:id, :cultura, :problema, :solucao, :estado, validado: false]
```

**Campos:**
- `:id` - Identificador único
- `:cultura` - Tipo de planta
- `:problema` - Problema identificado
- `:solucao` - Solução prescrita
- `:estado` - Unidade Federativa
- `:validado` - Boolean com valor padrão `false`

### Criando uma Receita

```elixir
# Forma 1: Usando %{}
receita = %Agrotis.Receita{id: 101}

# Forma 2: Usando Map.new
receita = Map.new(%{id: 101}, fn {k, v} -> {k, v} end)

# Valores padrão são aplicados automaticamente
receita.validado  # false
receita.cultura   # nil
```

---

## Parte 2: Imutabilidade na Prática

### Transformando Dados sem Mutação

```elixir
# Estado inicial
receita_vazia = %Agrotis.Receita{id: 101}

# Primeira transformação (cria nova cópia)
receita_com_cultura = Map.put(receita_vazia, :cultura, "Soja")

# Segunda transformação (cria outra nova cópia)
receita_com_problema = Map.put(receita_com_cultura, :problema, "Ferrugem Asiática")

# Todas coexistem:
receita_vazia                # {id: 101, cultura: nil, ...}
receita_com_cultura          # {id: 101, cultura: "Soja", ...}
receita_com_problema         # {id: 101, cultura: "Soja", problema: "Ferrugem", ...}
```

### Sintaxe de Atualização

```elixir
# Sintaxe preferida em Elixir para Structs:
receita = %Agrotis.Receita{id: 1, cultura: "Soja"}
receita_atualizada = %{receita | problema: "Ferrugem"}

# Equivalente mas mais verboso:
receita_atualizada = Map.put(receita, :problema, "Ferrugem")
```

### Por que isso importa?

```
BEFORE (Linguagens com Mutação - ex: Python, Java)
═════════════════════════════════════════════════════
Thread 1                      Thread 2
valida_uf(receita, "PR")      troca_produto(receita, "X")
        ↓                              ↓
    receita mutada              receita mutada
    (STATE CORRUPTION!)


AFTER (Elixir - Imutável)
═════════════════════════════════════════════════════
Thread 1                      Thread 2
receita1 =                    receita2 =
validar_uf(receita, "PR")     trocar_produto(receita, "X")
        ↓                              ↓
   Receita nova             Receita diferente
  (SEM CONFLITOS!)
```

---

## Parte 3: Pipeline Operator

### Introdução ao `|>`

O operador **pipe** `|>` passa o resultado da expressão anterior como **primeiro argumento** da próxima função.

```elixir
# SEM pipe (aninhado, difícil de ler):
resultado = validar_uf(
  prescrever_solucao(
    diagnosticar_problema(
      definir_cultura(
        nova_receita(2026),
        "Milho"
      ),
      "Lagarta"
    ),
    "Inseticida Beta"
  ),
  "PR"
)

# COM pipe (legível, linear):
resultado =
  nova_receita(2026)
  |> definir_cultura("Milho")
  |> diagnosticar_problema("Lagarta")
  |> prescrever_solucao("Inseticida Beta")
  |> validar_uf("PR")
```

### Qual é a Vantagem?

1. **Legibilidade**: Fluxo de cima para baixo, como um pipeline real
2. **Manutenibilidade**: Fácil adicionar/remover etapas
3. **Rastreabilidade**: Cada linha é uma transformação clara
4. **Composição**: Funções pequenas e puras encadeadas

### Estrutura das Funções

```elixir
def definir_cultura(receita, cultura) do
  # O pipe passa receita como PRIMEIRO argumento
  %{receita | cultura: cultura}
end

# Equivalente a:
def definir_cultura(receita, cultura) do
  Map.put(receita, :cultura, cultura)
end
```

---

## Parte 4: Rebinding

### O que é Rebinding?

**Rebinding** é quando você reatribui uma variável a um novo valor.
É IMPORTANTE notar que isso **não é mutação**, é apenas mudar a "etiqueta" para apontar a outro local de memória.

```elixir
receita = %Receita{id: 50}                           # Aponta para obj_1
original = receita                                   # original também aponta para obj_1

receita = %{receita | cultura: "Trigo"}              # receita aponta para obj_2
receita = %{receita | problema: "Oídio"}             # receita aponta para obj_3

# Resultado:
original  # Ainda aponta para obj_1 (vazio)
receita   # Aponta para obj_3 (com todas as mudanças)
```

### Visualização de Memória

```
Passo 1: receita = %Receita{id: 50}
┌─────────────────────────────┐
│ receita ──→ {id: 50, ...}   │
└─────────────────────────────┘

Passo 2: original = receita
┌─────────────────────────────┐
│ receita ──┐                 │
│           ├─→ {id: 50, ...} │
│ original ─┘                 │
└─────────────────────────────┘

Passo 3: receita = %{receita | cultura: "Trigo"}
┌──────────────────────────────────────┐
│ original ──→ {id: 50, ...}           │
│ receita  ──→ {id: 50, cultura: ...}  │
└──────────────────────────────────────┘

Passo 4: receita = %{receita | problema: "Oídio"}
┌───────────────────────────────────────────────┐
│ original ──→ {id: 50, ...}                    │
│ receita  ──→ {id: 50, cultura: ..., ...}      │
└───────────────────────────────────────────────┘
```

---

## Parte 5: Pattern Matching

### Conceito Fundamental

**Pattern Matching** permite você:
1. Verificar se dados correspondem a um padrão
2. Capturar e extrair valores
3. Implementar lógica condicional elegantemente

### Exemplo: Validador de Receitas

```elixir
def validar(_cultura, _problema, "Paraquat_X", "RS") do
  {:erro, "Produto proibido em RS."}
end

def validar(:soja, :ferrugem_asiatica, solucao, "PR") do
  {:ok, "Válida para PR. Solução: #{solucao}"}
end

def validar(:milho, :ferrugem_asiatica, _solucao, _estado) do
  {:erro, "Milho não tem ferrugem asiática."}
end

def validar(cultura, problema, solucao, estado) do
  {:ok, "Receita: #{cultura}/#{problema}/#{solucao}/#{estado}"}
end
```

### Ordem Importa!

As cláusulas são testadas de **cima para baixo**. As mais específicas devem vir primeiro:

```
1️⃣ Produto Proibido          (MUITO específica)
2️⃣ Soja + Ferrugem + PR      (Muito específica)
3️⃣ Milho + Ferrugem          (Específica)
4️⃣ Catch-all (genérica)      (Vem por último!)
```

### Padrões Comuns

```elixir
# Capturar todos os campos
def processar(%Receita{} = receita), do: receita

# Capturar campo específico
def processar(%Receita{estado: "PR"} = receita), do: receita

# Ignorar campo
def processar(%Receita{_problema: nil}), do: :vazio

# Capturar e vincular
def processar(%Receita{cultura: cultura, estado: estado}) do
  "#{cultura} em #{estado}"
end

# Padrão "_" ignora tudo
def processar(_), do: :desconhecido
```

---

## Como Executar

### 1. Executar Todos os Exemplos

```bash
# Dentro do diretório do projeto
iex -S mix

# No terminal IEx:
iex> Agrotis.Receita.executar_aula_completa()
```

### 2. Executar Teste Específico

```bash
# Rodar todos os testes
mix test

# Rodar teste de um módulo
mix test test/agrotis_receita_test.exs

# Rodar teste com verbosidade
mix test --verbose
```

### 3. Explorar Interativamente

```bash
iex -S mix

# Criar uma receita
iex> alias Agrotis.Receita.Emissor
iex> receita = Emissor.nova_receita(1) |> Emissor.definir_cultura("Soja")
%Agrotis.Receita{id: 1, cultura: "Soja", ...}

# Inspecionar o estado
iex> inspect(receita)

# Validar com pattern matching
iex> Agrotis.Receita.ValidadorReceita.validar(:soja, :ferrugem_asiatica, "Inseticida", "PR")
{:ok, "Receita válida para PR. Solução: Inseticida"}
```

---

## Exercícios Propostos

### 🟢 Nível 1: Básico

1. **Crie uma receita** com as seguintes transformações:
   - ID: 2025
   - Cultura: "Trigo"
   - Problema: "Oídio"
   - Solução: "Fungicida Z"
   - Estado: "RS"

2. **Prove a imutabilidade**: Crie uma receita, guarde uma referência, depois aplique transformações e mostre que a referência original está intacta.

3. **Use pattern matching**: Implemente uma função `eh_valida?(receita)` que retorna `true` se `validado: true`, `false` caso contrário.

### 🟡 Nível 2: Intermediário

4. **Estenda o Emissor**: Adicione uma função `adicionar_dose_recomendada/2` que:
   - Recebe uma receita e uma dose
   - Retorna a receita atualizada com a dose
   - Use o pattern matching para validar que a dose é > 0

5. **Melhore o Validador**: Adicione uma regra:
   - Se a cultura é "Algodão" E o estado é "SP", a receita é automáticamente validada
   - Se a cultura é "Cana" E o estado é "RJ", é NEGADA

### 🔴 Nível 3: Avançado

6. **Crie um histórico**: Implemente uma estrutura que:
   - Guarde cada transformação de uma receita
   - Mostre o "antes" e "depois" de cada passo
   - Implemente um `rollback` para voltar ao estado anterior

7. **Pipeline com Guards**: Adicione guards (condições) às funções:
   ```elixir
   def validar_uf(receita, uf) when uf in ["PR", "MT", "RS"] do
     # ...
   end
   ```

---

## 📝 Resumo dos Conceitos

| Conceito | Descrição | Benefício |
|----------|-----------|-----------|
| **Imutabilidade** | Dados nunca mudam in-place | Sem race conditions, auditoria fácil |
| **Pipeline** | Encadeia transformações | Código legível e linear |
| **Rebinding** | Reatribui variáveis a novos valores | Simples, sem efeitos colaterais |
| **Pattern Matching** | Captura e valida padrões de dados | Lógica elegante, sem if/else aninhados |
| **Struct** | Dados tipados com campos nomeados | Segurança de tipo, documentação |

---

## 🔗 Referências Úteis

- [Elixir Docs - Pattern Matching](https://hexdocs.pm/elixir/pattern_matching.html)
- [Elixir Docs - Structs](https://hexdocs.pm/elixir/structs.html)
- [Pipe Operator](https://hexdocs.pm/elixir/pipe_operator.html)
- [Immutability in Elixir](https://elixir-lang.org/blog/2020/04/10/immutability-is-not-about-data-structures/)

---

**Criado em:** 19 de janeiro de 2026  
**Projeto:** Agrotis - Aula de Pattern Matching e Imutabilidade em Elixir
