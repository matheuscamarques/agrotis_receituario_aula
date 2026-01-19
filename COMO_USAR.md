# 🚀 Como Usar Esta Aula

## 1️⃣ Começar Rápido

### Opção A: Ver todos os exemplos em ação
```bash
iex -S mix
iex> Agrotis.Receita.executar_aula_completa()
```

### Opção B: Fazer os exercícios
```bash
iex -S mix
iex> Agrotis.Exercicios.executar_todos()
```

### Opção C: Rodar os testes
```bash
mix test
```

---

## 2️⃣ Estrutura dos Arquivos

```
📦 agrotis
├── 📄 lib/
│   ├── agrotis.ex                    ← Arquivo principal (pode ignorar)
│   └── agrotis/
│       ├── 📚 receita.ex             ← ⭐ AULA COMPLETA (5 partes)
│       ├── 🎓 exercicios.ex          ← ⭐ 9 EXERCÍCIOS + SOLUÇÕES
│       └── application.ex            ← Configuração (pode ignorar)
│
├── 📋 test/
│   ├── agrotis_receita_test.exs      ← Testes da aula (16 testes)
│   ├── agrotis_exercicios_test.exs   ← Testes dos exercícios (19 testes)
│   └── test_helper.exs
│
├── 📖 AULA.md                        ← 📚 Guia Completo (com teoria e exercícios)
├── 📖 GUIA_RAPIDO.md                 ← Este arquivo!
├── README.md                         ← Projeto overview
└── mix.exs                           ← Configuração do Mix
```

---

## 3️⃣ As 5 Partes da Aula

### Parte 1: Structs
📍 `lib/agrotis/receita.ex` (linhas 1-40)

```elixir
defstruct [:id, :cultura, :problema, :solucao, :estado, validado: false]
```

**O que aprender:**
- Como definir uma struct com campos
- Valores padrão

**Exemplo:**
```elixir
iex> %Agrotis.Receita{id: 101}
```

---

### Parte 2: Imutabilidade
📍 `lib/agrotis/receita.ex` - função `exemplo_imutabilidade/0`

```elixir
receita_vazia = %Agrotis.Receita{id: 101}
receita_com_cultura = Map.put(receita_vazia, :cultura, "Soja")
# receita_vazia CONTINUA com cultura: nil ✓
```

**O que aprender:**
- Dados nunca mudam "in-place"
- Novas transformações criam cópias
- Referências antigas continuam válidas

**Como testar:**
```bash
iex> Agrotis.Receita.exemplo_imutabilidade()
```

---

### Parte 3: Pipeline Operator (`|>`)
📍 `lib/agrotis/receita/emissor.ex` - função `exemplo_pipeline/0`

```elixir
receita_final =
  nova_receita(2026)
  |> definir_cultura("Milho")
  |> diagnosticar_problema("Lagarta")
  |> prescrever_solucao("Inseticida Beta")
  |> validar_uf("PR")
```

**O que aprender:**
- Como encadear transformações
- Por que `|>` torna o código mais legível
- Fluxo linear de dados

**Como testar:**
```bash
iex> Agrotis.Receita.Emissor.exemplo_pipeline()
```

---

### Parte 4: Rebinding
📍 `lib/agrotis/receita/rebinding.ex` - função `exemplo_rebinding/0`

```elixir
receita = %Receita{id: 50}          # aponta para obj_1
original = receita                  # original também aponta para obj_1

receita = %{receita | cultura: "Trigo"}  # receita agora aponta para obj_2
# original CONTINUA apontando para obj_1 ✓
```

**O que aprender:**
- Rebinding é apenas reatribuir um nome/etiqueta
- Não é mutação
- Dados antigos são preservados se guardados

**Como testar:**
```bash
iex> Agrotis.Receita.Rebinding.exemplo_rebinding()
```

---

### Parte 5: Pattern Matching
📍 `lib/agrotis/receita/validador_receita.ex` - função `validar/4`

```elixir
# Regra 1: Muito específica
def validar(_cultura, _problema, "Paraquat_X", "RS") do
  {:erro, "Produto proibido em RS"}
end

# Regra 2: Específica
def validar(:soja, :ferrugem_asiatica, solucao, "PR") do
  {:ok, "Receita válida"}
end

# Regra 3: Genérica (vem por último)
def validar(cultura, problema, solucao, estado) do
  {:ok, "Receita: #{cultura}/#{problema}/..."}
end
```

**O que aprender:**
- Pattern matching é como "if/else" mas mais poderoso
- A ordem importa (específicas primeiro, genéricas depois)
- Elixir testa cláusulas de cima para baixo
- Sem if/else aninhados!

**Como testar:**
```bash
iex> Agrotis.Receita.ValidadorReceita.exemplo_pattern_matching()
```

---

## 4️⃣ Os 9 Exercícios

### Nível 1 (Básico)

**1.1** - Criar receita com transformações
```bash
iex> Agrotis.Exercicios.exercicio_1_1()
```

**1.2** - Provar imutabilidade
```bash
iex> Agrotis.Exercicios.exercicio_1_2()
```

**1.3** - Pattern matching simples
```bash
iex> Agrotis.Exercicios.exercicio_1_3()
```

---

### Nível 2 (Intermediário)

**2.1** - Estender o Emissor com nova função
```bash
iex> Agrotis.Exercicios.exercicio_2_1()
# Implementa: adicionar_dose_recomendada/2
```

**2.2** - Estender o Validador
```bash
iex> Agrotis.Exercicios.exercicio_2_2()
# Implementa: validar_estendido/4
```

**2.3** - Guards em pattern matching
```bash
iex> Agrotis.Exercicios.exercicio_2_3()
# Implementa: validar_receita_premium/1
```

---

### Nível 3 (Avançado)

**3.1** - Histórico de transformações
```bash
iex> Agrotis.Exercicios.exercicio_3_1()
# Implementa: HistoricoReceita (novo, voltar, avancar)
```

**3.2** - Sistema de Auditoria
```bash
iex> Agrotis.Exercicios.exercicio_3_2()
# Implementa: AuditoriaReceita (rastreamento de transformações)
```

---

## 5️⃣ Rodar Testes Específicos

### Todos os testes
```bash
mix test
```

### Apenas da aula
```bash
mix test test/agrotis_receita_test.exs
```

### Apenas dos exercícios
```bash
mix test test/agrotis_exercicios_test.exs
```

### Um teste específico
```bash
mix test test/agrotis_receita_test.exs --only "tag"
```

---

## 6️⃣ Exploração Interativa

```bash
iex -S mix

# Alias para facilitar
iex> alias Agrotis.Receita.{Emissor, ValidadorReceita}

# Criar uma receita
iex> r = Emissor.nova_receita(1)

# Inspecionar
iex> inspect(r)

# Transformar
iex> r = Emissor.definir_cultura(r, "Soja")

# Validar
iex> ValidadorReceita.validar(:soja, :ferrugem_asiatica, "Inseticida", "PR")
{:ok, "Receita válida para PR. Solução: Inseticida"}

# Recarregar código (útil durante desenvolvimento)
iex> recompile()
```

---

## 7️⃣ Estrutura de Dados

```
Receita
├── id: integer
├── cultura: atom | string
├── problema: atom | string
├── solucao: string
├── estado: string (UF: "PR", "MT", "RS", etc)
└── validado: boolean
```

---

## 8️⃣ Mapa Mental de Conceitos

```
IMUTABILIDADE
│
├─ Dados nunca mudam "in-place"
├─ Transformações criam cópias
├─ Sem race conditions
└─ Auditoria garantida

PATTERN MATCHING
│
├─ Verificar estrutura de dados
├─ Capturar valores
├─ Implementar lógica sem if/else
└─ Ordem importa!

PIPELINE OPERATOR (|>)
│
├─ Encadeia transformações
├─ Deixa código mais legível
├─ Fluxo linear
└─ Composição natural

REBINDING
│
├─ Reatribuição de variáveis
├─ Não é mutação
├─ Dados antigos preservados
└─ Apenas mudar "etiqueta"

STRUCTS
│
├─ Dados tipados com campos
├─ Valores padrão
├─ Segurança de tipo
└─ Documentação clara
```

---

## 9️⃣ Dúvidas Frequentes

### P: O código é mutável?
**R:** Não! Elixir é funcionalmente puro. Dados nunca mudam in-place.

### P: Por que Rebinding não é mutação?
**R:** Rebinding apenas muda a etiqueta (variável) para apontar a outro local. Os dados antigos não mudam.

### P: Qual é a diferença entre `%{struct | field: value}` e `Map.put()`?
**R:** Ambos funcionam, mas a primeira sintaxe é mais idiomática em Elixir para Structs.

### P: Quando usar Pattern Matching?
**R:** Sempre! É mais elegante que if/else e evita aninhamento.

### P: O Pipeline é mais rápido?
**R:** Não, apenas mais legível. O compilador otimiza ambos igualmente.

---

## 🔟 Roadmap de Aprendizado

```
1️⃣ Ler AULA.md completo
   ↓
2️⃣ Executar exemplos (Receita.executar_aula_completa())
   ↓
3️⃣ Tentar exercícios 1.1-1.3
   ↓
4️⃣ Consultar soluções em Exercicios.ex
   ↓
5️⃣ Tentar exercícios 2.1-2.3
   ↓
6️⃣ Explorar interativamente em iex
   ↓
7️⃣ Tentar exercícios 3.1-3.2
   ↓
8️⃣ Estender com suas próprias regras
   ↓
9️⃣ Ler código-fonte original em Receita.ex
   ↓
🔟 Modificar e experimentar!
```

---

## 📞 Como Executar

### Terminal

```bash
# Entrar no terminal Elixir interativo
iex -S mix

# Ver toda a aula
iex> Agrotis.Receita.executar_aula_completa()

# Ver todos os exercícios
iex> Agrotis.Exercicios.executar_todos()
```

### Testes

```bash
# Rodar todos
mix test

# Com mais informações
mix test --include tag:aula
```

---

## 📚 Referências Importantes

- 📖 [AULA.md](./AULA.md) - Guia Completo com Teoria
- 📖 [README.md](./README.md) - Overview do Projeto
- 📄 [lib/agrotis/receita.ex](./lib/agrotis/receita.ex) - Código Fonte
- 📄 [lib/agrotis/exercicios.ex](./lib/agrotis/exercicios.ex) - Exercícios + Soluções
- 🧪 [test/](./test/) - Testes

---

## ✅ Checklist de Aprendizado

Você domina Pattern Matching e Imutabilidade quando conseguir:

- [ ] Explicar por que imutabilidade importa
- [ ] Criar uma Struct com valores padrão
- [ ] Usar `%{struct | field: value}` sem pensar
- [ ] Encadear funções com `|>` naturalmente
- [ ] Implementar validação com pattern matching
- [ ] Usar guards em funções
- [ ] Entender quando rebinding ocorre
- [ ] Resolver os 9 exercícios sem consultar código
- [ ] Modificar o código e criar suas próprias regras
- [ ] Ensinar esses conceitos a alguém!

---

**Boa sorte! 🚀 Happy Learning!**

---

*Aula criada em 19 de janeiro de 2026 para o projeto Agrotis*
