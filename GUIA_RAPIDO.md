# 🌾 Agrotis - Aula de Pattern Matching e Imutabilidade em Elixir

> Uma jornada prática pelos conceitos fundamentais de Elixir usando exemplos do domínio de Receitas Agronômicas

![Status](https://img.shields.io/badge/status-completo-brightgreen)
![Tests](https://img.shields.io/badge/tests-16%20passing-brightgreen)
![Elixir](https://img.shields.io/badge/elixir-1.19-blue)

---

## 📋 O que você vai aprender

Este projeto é uma **aula interativa e prática** sobre:

✅ **Imutabilidade** - Por que os dados nunca mudam "in-place"  
✅ **Structs** - Como definir estruturas de dados tipadas  
✅ **Pipeline Operator (`|>`)** - Encadeamento elegante de transformações  
✅ **Rebinding** - Reatribuição de variáveis sem mutação  
✅ **Pattern Matching** - Captura e validação de padrões de dados  

## 🗂️ Estrutura do Projeto

```
agrotis/
├── lib/
│   ├── agrotis.ex                 # App principal
│   └── agrotis/
│       ├── application.ex         # Configuração da aplicação
│       └── receita.ex             # 🎯 AULA COMPLETA AQUI
├── test/
│   ├── agrotis_receita_test.exs   # Testes (16 casos)
│   └── test_helper.exs
├── AULA.md                        # 📚 Guia completo em Markdown
├── README.md                      # Este arquivo
├── mix.exs                        # Configuração do projeto
└── .formatter.exs                 # Estilo de código
```

## 🚀 Quick Start

### 1. Clonar ou entrar no projeto

```bash
cd agrotis
```

### 2. Rodar a aula completa com exemplos

```bash
iex -S mix

# No terminal IEx:
iex> Agrotis.Receita.executar_aula_completa()
```

### 3. Executar os testes

```bash
mix test

# Com mais detalhes:
mix test --verbose
```

### 4. Explorar interativamente

```bash
iex -S mix

# Criar uma receita com pipeline
iex> alias Agrotis.Receita.Emissor
iex> receita = Emissor.nova_receita(2026) 
              |> Emissor.definir_cultura("Soja")
              |> Emissor.diagnosticar_problema("Ferrugem Asiática")
              |> Emissor.prescrever_solucao("Inseticida Beta")
              |> Emissor.validar_uf("PR")

# Validar com pattern matching
iex> alias Agrotis.Receita.ValidadorReceita
iex> ValidadorReceita.validar(:soja, :ferrugem_asiatica, "Inseticida Beta", "PR")
{:ok, "Receita válida para PR. Solução: Inseticida Beta"}
```

---

## 📚 Módulos Principais

### `Agrotis.Receita`
A struct que define uma receita agronômica com os campos:
- `:id` - Identificador único
- `:cultura` - Tipo de planta (ex: "Soja", "Milho")
- `:problema` - Problema identificado (ex: "Ferrugem Asiática")
- `:solucao` - Solução prescrita (ex: "Inseticida Beta")
- `:estado` - Unidade Federativa (ex: "PR", "MT", "RS")
- `:validado` - Flag de validação (padrão: false)

### `Agrotis.Receita.Emissor`
Módulo com funções puras para criar e transformar receitas usando pipeline:

```elixir
nova_receita(id)
definir_cultura(receita, cultura)
diagnosticar_problema(receita, problema)
prescrever_solucao(receita, solucao)
validar_uf(receita, uf)
exemplo_pipeline()
```

### `Agrotis.Receita.Rebinding`
Demonstra o conceito de rebinding (reatribuição sem mutação)

### `Agrotis.Receita.ValidadorReceita`
Implementa validação com pattern matching:

```elixir
validar(cultura, problema, solucao, estado)
```

Regras implementadas:
1. Produto "Paraquat_X" é proibido em RS
2. Soja com Ferrugem Asiática em PR é validada
3. Milho nunca tem Ferrugem Asiática
4. Outras combinações são genéricamente aceitas

---

## 🎓 Exemplos Práticos

### Exemplo 1: Imutabilidade

```elixir
receita_vazia = %Agrotis.Receita{id: 101}
receita_com_cultura = Map.put(receita_vazia, :cultura, "Soja")
receita_com_problema = Map.put(receita_com_cultura, :problema, "Ferrugem")

# Todas coexistem com seus estados:
receita_vazia        # {id: 101, cultura: nil, ...}
receita_com_cultura  # {id: 101, cultura: "Soja", ...}
receita_com_problema # {id: 101, cultura: "Soja", problema: "Ferrugem", ...}
```

### Exemplo 2: Pipeline Operator

```elixir
receita_final =
  Emissor.nova_receita(2026)
  |> Emissor.definir_cultura("Milho")
  |> Emissor.diagnosticar_problema("Lagarta do Cartucho")
  |> Emissor.prescrever_solucao("Inseticida Beta")
  |> Emissor.validar_uf("PR")
```

### Exemplo 3: Pattern Matching

```elixir
def validar(:soja, :ferrugem_asiatica, solucao, "PR") do
  {:ok, "Receita válida para PR. Solução: #{solucao}"}
end

def validar(:milho, :ferrugem_asiatica, _solucao, _estado) do
  {:erro, "A ferrugem asiática não é alvo cadastrado para a cultura do Milho."}
end

def validar(_cultura, _problema, "Paraquat_X", "RS") do
  {:erro, "Produto proibido em RS."}
end

def validar(cultura, problema, solucao, estado) do
  {:ok, "Receita: #{cultura}/#{problema}/#{solucao}/#{estado}"}
end
```

---

## 📊 Cobertura de Testes

```
3 doctests    ✓ Exemplos de código na documentação
16 unit tests ✓ Casos de uso práticos

Total: 19 testes, 0 falhas
```

### Categorias de Testes

- ✅ **Imutabilidade** (3 testes) - Prova que dados não são alterados
- ✅ **Pipeline Operator** (5 testes) - Encadeamento e transformações
- ✅ **Rebinding** (1 teste) - Reatribuição de variáveis
- ✅ **Pattern Matching** (5 testes) - Validação com padrões
- ✅ **Integração** (1 teste) - Fluxo completo

---

## 💡 Conceitos-Chave

### Imutabilidade

Em Elixir, **dados nunca mudam**. Quando você "modifica" uma variável, na verdade:
1. Cria-se uma nova cópia dos dados
2. Aplica-se a transformação
3. Aponta-se a variável para a nova cópia

**Benefícios:**
- ✅ Sem race conditions
- ✅ Auditoria e rastreabilidade garantidas
- ✅ Eliminação de uma classe inteira de bugs

### Pattern Matching

Permite você verificar se dados correspondem a um padrão e capturar valores:

```elixir
case receita do
  %Receita{cultura: "Soja"} -> "É Soja"
  %Receita{cultura: "Milho"} -> "É Milho"
  _ -> "Outra cultura"
end
```

**A ordem importa!** As cláusulas mais específicas devem vir primeiro.

### Pipeline Operator (`|>`)

Passa o resultado da expressão anterior como primeiro argumento da próxima:

```elixir
# Antes (aninhado):
resultado = validar_uf(prescrever_solucao(diagnosticar_problema(...), ...), ...)

# Depois (pipeline - legível):
resultado = 
  nova_receita(2026)
  |> definir_cultura("Soja")
  |> diagnosticar_problema("Ferrugem")
  |> prescrever_solucao("Inseticida")
  |> validar_uf("PR")
```

---

## 📖 Documentação Completa

Veja [AULA.md](./AULA.md) para:

- Explicação detalhada de cada conceito
- Visualizações e diagramas
- Exercícios propostos (3 níveis de dificuldade)
- Referências externas

---

## 🛠️ Requisitos

- **Elixir** ≥ 1.19
- **Erlang** ≥ 26
- **Mix** (vem com Elixir)

### Instalação

```bash
# macOS (usando Homebrew)
brew install elixir

# Linux (Ubuntu/Debian)
sudo apt-get install elixir

# Ou baixe de: https://elixir-lang.org/install.html
```

---

## 🔧 Desenvolvimento

### Formatar código

```bash
mix format
```

### Verificar estilo

```bash
mix credo
```

### Executar linter

```bash
mix dialyzer
```

---

## 📝 Exercícios

### 🟢 Nível 1: Básico

1. Crie uma receita com todas as transformações usando pipeline
2. Prove que a imutabilidade funciona guardando referências
3. Implemente uma função `eh_valida?/1` com pattern matching

### 🟡 Nível 2: Intermediário

4. Adicione uma função `adicionar_dose_recomendada/2` ao Emissor
5. Estenda as regras do ValidadorReceita com novos padrões

### 🔴 Nível 3: Avançado

6. Crie um histórico de transformações
7. Implemente rollback para voltar a estados anteriores

---

## 🤝 Contribuindo

Sugestões e melhorias são bem-vindas! Para contribuir:

1. Faça um fork do projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

---

## 📄 Licença

Este projeto é licenciado sob a MIT License - veja o arquivo LICENSE para detalhes.

---

## 👨‍🏫 Sobre esta Aula

Desenvolvida como material educativo para ensinar os conceitos fundamentais de **Pattern Matching** e **Imutabilidade** em Elixir, usando exemplos práticos do domínio de **Receitas Agronômicas**.

**Criado:** 19 de janeiro de 2026  
**Projeto:** Agrotis

---

## 🔗 Referências Externas

- [Elixir Official Guide - Pattern Matching](https://hexdocs.pm/elixir/pattern_matching.html)
- [Elixir Official Guide - Structs](https://hexdocs.pm/elixir/structs.html)
- [Pipe Operator Documentation](https://hexdocs.pm/elixir/pipe_operator.html)
- [Immutability in Elixir - Blog Post](https://elixir-lang.org/blog/2020/04/10/immutability-is-not-about-data-structures/)

---

## 📞 Suporte

Dúvidas? Abra uma issue ou consulte:
- [Elixir Forum](https://elixirforum.com/)
- [Elixir Slack Community](https://elixir-slackin.herokuapp.com/)

---

**Happy Learning! 🚀**
