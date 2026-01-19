# 🌾 Agrotis

An interactive and practical course on **Pattern Matching and Immutability in Elixir**, using examples from the domain of agronomic recipes.

## 📚 What You'll Learn

- ✅ **Immutability** - Understanding why data never changes "in-place"
- ✅ **Structs** - Defining typed data structures
- ✅ **Pipeline Operator (`|>`)** - Elegant chaining of transformations
- ✅ **Rebinding** - Reassigning variables without mutation
- ✅ **Pattern Matching** - Capturing and validating data patterns

## 📦 Project Contents

### 📖 Documentation
- **[AULA.md](./AULA.md)** - Complete guide with theory, concepts, examples and detailed exercises
- **[GUIA_RAPIDO.md](./GUIA_RAPIDO.md)** - Quick overview, modules, tests and getting started
- **[COMO_USAR.md](./COMO_USAR.md)** - Interactive manual with step-by-step guide

### 💻 Learning Modules
- **[agrotis/receita.ex](./lib/agrotis/receita.ex)** - Main lesson with 5 theory parts + 4 submodules (500+ lines)
- **[agrotis/exercicios.ex](./lib/agrotis/exercicios.ex)** - 9 exercises with solutions (3 difficulty levels, 400+ lines)

### 🧪 Test Suite
- **35 unit tests** - Comprehensive coverage of immutability, pipelines, rebinding, and pattern matching
- **3 doctests** - Embedded examples in documentation
- **Status:** ✅ All tests passing

## Installation

If [available in Hex](https://hex.pm/docs/publish), the package can be installed
by adding `agrotis` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:agrotis, "~> 0.1.0"}
  ]
end
```

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can
be found at <https://hexdocs.pm/agrotis>.

