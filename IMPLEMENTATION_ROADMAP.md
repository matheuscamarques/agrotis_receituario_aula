# AGROTIS: Implementation Roadmap
## Pattern Matching & Immutability in Elixir for Agronomic Recipes

---

## Table of Contents

1. [Introduction](#introduction)
2. [Core Concepts](#core-concepts)
3. [Part 1: Data Structures & Immutability](#part-1-data-structures--immutability)
4. [Part 2: Pure Functions & Pipeline Operator](#part-2-pure-functions--pipeline-operator)
5. [Part 3: Pattern Matching & Validation](#part-3-pattern-matching--validation)
6. [Part 4: Advanced Patterns](#part-4-advanced-patterns)
7. [Part 5: Exercises & Practice](#part-5-exercises--practice)
8. [Complete Code Flow Example](#complete-code-flow-example)

---

## Introduction

### What is AGROTIS?

AGROTIS is an educational project that demonstrates **Pattern Matching** and **Immutability** principles in Elixir through a realistic business scenario: the creation and validation of **agronomic recipes** (technical recommendations for crop management).

### Why These Concepts Matter

In Brazilian agriculture, regulations (Federal Law nº 6.894/1980) require strict traceability of all technical recommendations. This makes it perfect for learning Elixir's functional paradigm because:

- **Immutability** guarantees data integrity - each transformation creates a new version, never modifying the original
- **Pattern Matching** enables elegant validation logic without nested if/else statements
- **Pure Functions** eliminate race conditions and make code predictable

### The Scenario

An **agronomic recipe** is a technical document that specifies:
- Which crop (e.g., "Soybeans", "Corn", "Wheat")
- What problem exists (e.g., "Asian Rust", "Fall Armyworm")
- What solution is recommended (e.g., "Beta Insecticide")
- Which state/region it applies to (e.g., "PR", "MT", "RS")
- Whether it's been officially validated

Each step in the recipe creation process is **immutable** - instead of changing the recipe, we create new versions through transformations.

---

## Core Concepts

### 1. What is Immutability?

**Definition**: In Elixir, variables cannot be changed after assignment. Instead of modifying data in-place, we create new copies with the desired changes.

```elixir
# JavaScript (mutable) - WRONG in Elixir
let recipe = {id: 1, crop: null};
recipe.crop = "Soybeans";  // Original is modified
```

```elixir
# Elixir (immutable) - CORRECT
recipe = %Recipe{id: 1, crop: nil}
recipe_with_crop = %{recipe | crop: "Soybeans"}  # New copy created

# Original is STILL unmodified
IO.inspect(recipe)  # %Recipe{id: 1, crop: nil}
```

**Advantages**:
- ✅ No race conditions in multi-threaded environments
- ✅ Complete data history (for audit trails)
- ✅ Prevents accidental mutations
- ✅ Easier debugging (data never changes unexpectedly)

### 2. What is Pattern Matching?

**Definition**: A way to destructure and match data against specific patterns, used for both extraction and validation.

```elixir
# Simple pattern matching
%Recipe{validated: true} = recipe  # Only matches if validated is true
# If it doesn't match, raises MatchError

# Pattern matching in function clauses
def is_valid?(%Recipe{validated: true}), do: true
def is_valid?(%Recipe{validated: false}), do: false
# Elixir picks the right clause based on the data pattern
```

**Advantages**:
- ✅ No nested if/else statements
- ✅ Data extraction and validation in one step
- ✅ Exhaustive - forces you to handle all cases
- ✅ More readable and maintainable code

### 3. The Pipeline Operator (|>)

**Definition**: The `|>` operator passes the result of one function as the first argument to the next function.

```elixir
# Without pipeline (hard to read)
recipe_with_crop = set_crop(new_recipe(2026), "Corn")
recipe_diagnosed = diagnose_problem(recipe_with_crop, "Fall Armyworm")
final_recipe = validate_state(recipe_diagnosed, "PR")

# With pipeline (readable and linear)
final_recipe =
  new_recipe(2026)
  |> set_crop("Corn")
  |> diagnose_problem("Fall Armyworm")
  |> validate_state("PR")
```

**Advantages**:
- ✅ Reads like a natural workflow
- ✅ Easy to add/remove steps
- ✅ Visual flow of transformations

---

## Part 1: Data Structures & Immutability

### Step 1.1: Define the Recipe Struct

The first step is defining the **data structure** that represents an agronomic recipe.

**File**: `lib/agrotis/recipe.ex`

```elixir
defmodule Agrotis.Recipe do
  @doc """
  Struct that defines the format of an agronomic recipe.
  
  Fields:
    - :id - Unique recipe identifier
    - :crop - Type of plant (e.g., "Soybeans", "Corn")
    - :problem - Identified problem (e.g., "Asian Rust")
    - :solution - Prescribed solution (e.g., "Beta Insecticide")
    - :state - State where applied (e.g., "PR", "MT", "RS")
    - :validated - Flag indicating if recipe was validated (default: false)
  """
  defstruct [:id, :crop, :problem, :solution, :state, validated: false]
end
```

**Key Points**:
- A **struct** is like a class in OOP, but immutable
- Default value for `:validated` is `false`
- Other fields default to `nil`

### Step 1.2: Understand Immutability in Practice

Create a recipe and demonstrate that modifications don't change the original:

```elixir
# Create initial recipe
recipe1 = %Recipe{id: 101}

# "Modify" it (actually create a new copy)
recipe2 = %{recipe1 | crop: "Soybeans"}
recipe3 = %{recipe2 | problem: "Asian Rust"}

# PROOF: Original is still unchanged
IO.inspect(recipe1)  # %Recipe{id: 101, crop: nil, problem: nil, ...}
IO.inspect(recipe3)  # %Recipe{id: 101, crop: "Soybeans", problem: "Asian Rust", ...}
```

**The Immutability Contract**:
```elixir
%{old_struct | field: new_value}
# Returns a NEW struct with the updated field
# Never modifies the original
```

### Step 1.3: Rebinding (Variable Reassignment)

In Elixir, you can "rebind" a variable to a new value:

```elixir
# Rebinding is common in Elixir
recipe = Issuer.new_recipe(2026)
recipe = Issuer.set_crop(recipe, "Corn")
recipe = Issuer.diagnose_problem(recipe, "Fall Armyworm")

# This is NOT mutation - each line creates a new variable binding
# The old values are discarded (or kept for audit)
```

**Pattern Matching & Rebinding**:
```elixir
# Extract values while rebinding
%Recipe{crop: crop, problem: problem} = recipe

# Now 'crop' and 'problem' hold the extracted values
IO.puts("Crop: #{crop}, Problem: #{problem}")
```

---

## Part 2: Pure Functions & Pipeline Operator

### Step 2.1: Create the Issuer Module

The **Issuer** is responsible for creating and transforming recipes. Each function is **pure** - it takes a recipe and returns a new one, without side effects.

**File**: `lib/agrotis/recipe/issuer.ex`

```elixir
defmodule Agrotis.Recipe.Issuer do
  alias Agrotis.Recipe

  # Creates a new empty recipe with an ID
  def new_recipe(id) do
    %Recipe{id: id}
  end

  # Sets the crop of the recipe
  def set_crop(recipe, crop) do
    %{recipe | crop: crop}
  end

  # Diagnoses the plantation problem
  def diagnose_problem(recipe, problem) do
    %{recipe | problem: problem}
  end

  # Prescribes the solution
  def prescribe_solution(recipe, solution) do
    %{recipe | solution: solution}
  end

  # Validates the state (UF) of the recipe
  def validate_state(recipe, state) do
    if state in ["PR", "MT", "RS"] do
      %{recipe | state: state, validated: true}
    else
      %{recipe | state: state, validated: false}
    end
  end
end
```

**Why Pure Functions?**

A pure function:
1. **Takes inputs** (recipe and new value)
2. **Returns output** (new recipe)
3. **No side effects** (doesn't change the original, doesn't print, doesn't access external state)

```elixir
# Pure - safe to call multiple times
def set_crop(recipe, crop) do
  %{recipe | crop: crop}
end

# NOT pure - has side effects
def set_crop_bad(recipe, crop) do
  IO.puts("Changing crop!")  # Side effect
  %{recipe | crop: crop}
end
```

### Step 2.2: Use the Pipeline Operator

Chain transformations using `|>`:

```elixir
final_recipe =
  Issuer.new_recipe(2026)
  |> Issuer.set_crop("Corn")
  |> Issuer.diagnose_problem("Fall Armyworm")
  |> Issuer.prescribe_solution("Beta Insecticide")
  |> Issuer.validate_state("PR")

# Result:
# %Recipe{
#   id: 2026,
#   crop: "Corn",
#   problem: "Fall Armyworm",
#   solution: "Beta Insecticide",
#   state: "PR",
#   validated: true
# }
```

**How the Pipeline Works**:

```elixir
# This:
new_recipe(2026)
|> set_crop("Corn")

# Is equivalent to:
set_crop(new_recipe(2026), "Corn")

# The |> operator passes the result as the FIRST argument
```

**Visual Comparison**:

| Without Pipeline | With Pipeline |
|-----------------|---------------|
| Hard to read | Clear flow |
| Nested calls | Linear steps |
| Hard to modify | Easy to add/remove steps |
| `f(g(h(x)))` | `h(x) \|> g() \|> f()` |

---

## Part 3: Pattern Matching & Validation

### Step 3.1: Simple Pattern Matching

Use pattern matching to extract data:

```elixir
def describe_recipe(%Recipe{crop: crop, problem: problem}) do
  "Treating #{problem} on #{crop}"
end

# When called:
describe_recipe(recipe)  # Extracts crop and problem automatically
# Result: "Treating Fall Armyworm on Corn"
```

### Step 3.2: Pattern Matching with Guards

Use **guards** to add extra conditions:

```elixir
def is_valid?(%Recipe{validated: true}), do: true
def is_valid?(%Recipe{validated: false}), do: false

def validate_premium_recipe(%Recipe{id: id, validated: true}) when id >= 1000 do
  {:ok, "Premium recipe validated"}
end

def validate_premium_recipe(%Recipe{id: id}) when id < 1000 do
  {:error, "ID must be >= 1000"}
end
```

**Guards are conditions that must be true**:
```elixir
def process(value) when is_number(value) and value > 0 do
  "Processing positive number"
end
```

### Step 3.3: Recipe Validation with Pattern Matching

**File**: `lib/agrotis/recipe/recipe_validator.ex`

The validation logic uses pattern matching to handle specific business rules:

```elixir
defmodule Agrotis.Recipe.RecipeValidator do
  # Rule 1: Prohibited Product in RS - MOST SPECIFIC (comes first)
  def validate(_crop, _problem, "Paraquat_X", "RS") do
    {:error, "Product prohibited in Rio Grande do Sul"}
  end

  # Rule 2: Soybeans + Asian Rust in PR - VERY SPECIFIC
  def validate(:soybeans, :asian_rust, solution, "PR") do
    {:ok, "Recipe valid for PR: #{solution}"}
  end

  # Rule 3: Corn does NOT have Asian Rust - SPECIFIC
  def validate(:corn, :asian_rust, _solution, _state) do
    {:error, "Asian rust is not a target for Corn"}
  end

  # Rule 4: Generic catch-all - LEAST SPECIFIC (comes last)
  def validate(crop, problem, solution, state) do
    {:ok, "Recipe issued: #{crop} / #{problem} / #{solution} / #{state}"}
  end
end
```

**Key Principle: Order Matters!**

Elixir tests clauses **from top to bottom** and uses the **first match**:

```elixir
# This WORKS correctly:
def validate(:soybeans, :asian_rust, solution, "PR") do  # Specific
  {:ok, "..."}
end
def validate(crop, problem, solution, state) do  # Generic
  {:ok, "..."}
end

# This DOESN'T work:
def validate(crop, problem, solution, state) do  # Generic (matches first!)
  {:ok, "..."}
end
def validate(:soybeans, :asian_rust, solution, "PR") do  # Never reached!
  {:ok, "..."}
end
```

**Usage Example**:

```elixir
RecipeValidator.validate(:soybeans, :asian_rust, "Beta", "PR")
# Returns: {:ok, "Recipe valid for PR: Beta"}

RecipeValidator.validate(:corn, :asian_rust, "Whatever", "RS")
# Returns: {:error, "Asian rust is not a target for Corn"}

RecipeValidator.validate(:wheat, :powdery_mildew, "Fungicide", "MT")
# Returns: {:ok, "Recipe issued: wheat / powdery_mildew / Fungicide / MT"}
```

---

## Part 4: Advanced Patterns

### Step 4.1: Technical Responsibility (TR) & ART

**File**: `lib/agrotis/recipe/technical_responsible.ex`

In Brazil, all agronomic recipes must be supervised by a certified professional (Agronomist or Forest Engineer). This is documented via an **ART** (Anotação de Responsabilidade Técnica).

```elixir
defmodule Agrotis.Recipe.TechnicalResponsible do
  defstruct [:name, :crea_number, :profession, :email, :signature_date]

  def new(name, crea_number, profession, email \\ nil) do
    %TechnicalResponsible{
      name: name,
      crea_number: crea_number,
      profession: profession,
      email: email,
      signature_date: Date.utc_today()
    }
  end

  def supervise(recipe, responsible) do
    {%{recipe | validated: true}, responsible}
  end

  # Pattern matching on TR + Recipe tuple
  def validate_art({recipe, %TechnicalResponsible{profession: "Agronomist"}}) do
    {:ok, "ART valid: Agronomist #{recipe.id}"}
  end

  def validate_art({_recipe, %TechnicalResponsible{profession: _other}}) do
    {:error, "Only Agronomists can issue ARTs"}
  end
end
```

**Pattern Matching with Tuples**:

```elixir
# When a function returns multiple related values, use tuples
{recipe, responsible} = Issuer.supervise(recipe)

# Pattern match in function clause
def validate_art({recipe, responsible}) do
  # Both recipe and responsible are extracted
end

# Or destructure more deeply
def validate_art({%Recipe{validated: true}, %TR{profession: prof}}) do
  # Only matches if recipe is validated AND profession matches
end
```

### Step 4.2: Recipe History & Rollback

**File**: `lib/agrotis/exercises.ex` (RecipeHistory module)

Track all transformations and enable navigation through history:

```elixir
defmodule Agrotis.Exercises.RecipeHistory do
  defstruct [:recipes, :current_index]

  def new do
    %RecipeHistory{recipes: [], current_index: -1}
  end

  def add_state(history, recipe) do
    valid_recipes =
      if history.current_index >= 0 do
        Enum.slice(history.recipes, 0..(history.current_index))
      else
        []
      end

    new_list = valid_recipes ++ [recipe]

    %{
      history
      | recipes: new_list,
        current_index: length(new_list) - 1
    }
  end

  def current_state(history) do
    Enum.at(history.recipes, history.current_index)
  end

  def go_back(history) do
    if history.current_index > 0 do
      %{history | current_index: history.current_index - 1}
    else
      history
    end
  end

  def go_forward(history) do
    if history.current_index < length(history.recipes) - 1 do
      %{history | current_index: history.current_index + 1}
    else
      history
    end
  end
end
```

**Pattern Matching with Lists**:

```elixir
# Match against list structure
def process([head | tail]) do
  # head is first element, tail is rest
end

def process([]) do
  # Empty list
end

# Using Enum with pattern matching
Enum.slice(list, 0..index)  # Get slice from 0 to index
Enum.at(list, index)        # Get element at index
```

### Step 4.3: Audit System

**File**: `lib/agrotis/exercises.ex` (RecipeAudit module)

Log every transformation for complete traceability:

```elixir
defmodule Agrotis.Exercises.RecipeAudit do
  defstruct [:recipe, :logs]

  def new(id) do
    %RecipeAudit{
      recipe: Issuer.new_recipe(id),
      logs: ["Recipe created with ID: #{id}"]
    }
  end

  def set_crop(audit, crop) do
    new_recipe = Issuer.set_crop(audit.recipe, crop)
    new_log = "Crop set: #{crop}"

    %{
      audit
      | recipe: new_recipe,
        logs: audit.logs ++ [new_log]
    }
  end

  def report(audit) do
    Enum.each(audit.logs, fn log -> IO.puts("  📝 #{log}") end)
    IO.inspect(audit.recipe, label: "Final Recipe")
  end
end
```

**Key Concept: Immutable Data Accumulation**

```elixir
# Build up logs immutably
logs = []
logs = logs ++ ["Step 1"]  # New list created
logs = logs ++ ["Step 2"]  # New list created
logs = logs ++ ["Step 3"]  # New list created

IO.inspect(logs)  # ["Step 1", "Step 2", "Step 3"]
```

---

## Part 5: Exercises & Practice

### Exercise 1.1: Create a Recipe with All Transformations

**Goal**: Use pattern matching and the pipeline to create a complete recipe.

```elixir
def exercise_1_1 do
  recipe =
    Issuer.new_recipe(2026)
    |> Issuer.set_crop("Wheat")
    |> Issuer.diagnose_problem("Powdery Mildew")
    |> Issuer.prescribe_solution("Fungicide Z")
    |> Issuer.validate_state("RS")

  IO.inspect(recipe, label: "Exercise 1.1: Recipe Created")
  recipe
end
```

### Exercise 1.2: Prove Immutability

**Goal**: Show that original data is never modified.

```elixir
def exercise_1_2 do
  original_recipe = %Recipe{id: 100, crop: "Soybeans"}
  saved_reference = original_recipe

  # Apply transformations
  transformed_recipe = %{original_recipe | problem: "Rust"}
  transformed_recipe = %{transformed_recipe | solution: "Insecticide"}

  # Verify original is unchanged
  if saved_reference.problem == nil and saved_reference.solution == nil do
    IO.puts("✅ PROVEN: Original reference was not changed!")
  else
    IO.puts("❌ ERROR: Something changed!")
  end
end
```

### Exercise 1.3: Simple Pattern Matching

**Goal**: Use pattern matching to identify valid recipes.

```elixir
def is_valid?(%Recipe{validated: true}), do: true
def is_valid?(%Recipe{validated: false}), do: false

def exercise_1_3 do
  valid_recipe = Issuer.new_recipe(1) |> Issuer.validate_state("PR")
  invalid_recipe = Issuer.new_recipe(2) |> Issuer.validate_state("SP")

  IO.inspect(is_valid?(valid_recipe), label: "Validated recipe")
  IO.inspect(is_valid?(invalid_recipe), label: "Not validated recipe")
end
```

### Exercise 2.1: Extend the Issuer

**Goal**: Add a new function that adds a recommended dose.

```elixir
def add_recommended_dose(recipe, dose) when is_number(dose) and dose > 0 do
  %{recipe | solution: "#{recipe.solution} (Dose: #{dose}L/ha)"}
end

def add_recommended_dose(_recipe, _dose) do
  raise ArgumentError, "Dose must be a positive number"
end
```

### Exercise 2.2: Extend the Validator

**Goal**: Add new validation rules with pattern matching.

```elixir
def validate_extended(:cotton, _problem, _solution, "SP") do
  {:ok, "Cotton in SP is automatically validated"}
end

def validate_extended(:sugarcane, _problem, _solution, "RJ") do
  {:error, "Sugarcane is not permitted in RJ"}
end

def validate_extended(crop, problem, solution, state) do
  RecipeValidator.validate(crop, problem, solution, state)
end
```

### Exercise 2.3: Guards in Pattern Matching

**Goal**: Use guards to validate premium recipes.

```elixir
def validate_premium_recipe(%Recipe{id: id, validated: true}) when id >= 1000 do
  {:ok, "Premium recipe validated"}
end

def validate_premium_recipe(%Recipe{id: id}) when id < 1000 do
  {:error, "ID must be >= 1000"}
end

def validate_premium_recipe(%Recipe{validated: false}) do
  {:error, "Recipe is not validated"}
end
```

### Exercise 3.1: History of Transformations

**Goal**: Implement recipe history with rollback capability.

```elixir
history =
  RecipeHistory.new()
  |> RecipeHistory.add_state(Issuer.new_recipe(100))
  |> RecipeHistory.add_state(
    Issuer.new_recipe(100) |> Issuer.set_crop("Soybeans")
  )
  |> RecipeHistory.add_state(
    Issuer.new_recipe(100)
    |> Issuer.set_crop("Soybeans")
    |> Issuer.diagnose_problem("Rust")
  )

# Navigate through history
history_back = RecipeHistory.go_back(history)
history_forward = RecipeHistory.go_forward(history_back)
```

### Exercise 3.2: Audit System

**Goal**: Create an audit trail for complete recipe traceability.

```elixir
audit =
  RecipeAudit.new(2026)
  |> RecipeAudit.set_crop("Corn")
  |> RecipeAudit.diagnose_problem("Fall Armyworm")
  |> RecipeAudit.prescribe_solution("Beta Insecticide")
  |> RecipeAudit.validate_state("PR")

RecipeAudit.report(audit)
```

---

## Complete Code Flow Example

### Scenario: Creating a Complete Agronomic Recipe

Let's trace through an entire workflow:

#### Step 1: Create the Recipe

```elixir
recipe = Issuer.new_recipe(2026)
# Result: %Recipe{id: 2026, crop: nil, problem: nil, solution: nil, state: nil, validated: false}
```

#### Step 2: Add Crop Information

```elixir
recipe = Issuer.set_crop(recipe, "Corn")
# Result: %Recipe{id: 2026, crop: "Corn", problem: nil, solution: nil, state: nil, validated: false}
# NOTE: recipe is REBOUND (the variable now points to the new struct)
```

#### Step 3: Diagnose the Problem

```elixir
recipe = Issuer.diagnose_problem(recipe, "Fall Armyworm")
# Result: %Recipe{id: 2026, crop: "Corn", problem: "Fall Armyworm", solution: nil, state: nil, validated: false}
```

#### Step 4: Prescribe a Solution

```elixir
recipe = Issuer.prescribe_solution(recipe, "Beta Insecticide")
# Result: %Recipe{id: 2026, crop: "Corn", problem: "Fall Armyworm", solution: "Beta Insecticide", state: nil, validated: false}
```

#### Step 5: Validate for a Specific State

```elixir
recipe = Issuer.validate_state(recipe, "PR")
# Result: %Recipe{id: 2026, crop: "Corn", problem: "Fall Armyworm", solution: "Beta Insecticide", state: "PR", validated: true}
```

#### Using the Pipeline (Same Result, Better Readability)

```elixir
final_recipe =
  Issuer.new_recipe(2026)
  |> Issuer.set_crop("Corn")
  |> Issuer.diagnose_problem("Fall Armyworm")
  |> Issuer.prescribe_solution("Beta Insecticide")
  |> Issuer.validate_state("PR")

# Final result:
# %Recipe{
#   id: 2026,
#   crop: "Corn",
#   problem: "Fall Armyworm",
#   solution: "Beta Insecticide",
#   state: "PR",
#   validated: true
# }
```

#### Pattern Matching to Extract Data

```elixir
# Extract specific fields
%Recipe{crop: crop, problem: problem, solution: solution} = final_recipe

IO.puts("Problem: #{problem} on #{crop}, Solution: #{solution}")
# Output: "Problem: Fall Armyworm on Corn, Solution: Beta Insecticide"
```

#### Validation with Pattern Matching

```elixir
case RecipeValidator.validate(:corn, :fall_armyworm, "Beta Insecticide", "PR") do
  {:ok, message} -> 
    IO.puts("✅ #{message}")
  {:error, message} -> 
    IO.puts("❌ #{message}")
end
# Output: "✅ Recipe issued: corn / fall_armyworm / Beta Insecticide / PR"
```

---

## Key Takeaways

### 1. Immutability

| Concept | Example | Benefit |
|---------|---------|---------|
| Create new struct | `%{recipe \| crop: "Corn"}` | Original never changes |
| Rebind variable | `recipe = Issuer.set_crop(recipe, "Corn")` | Clear intent of transformation |
| No side effects | Pure functions only | Predictable, testable code |

### 2. Pattern Matching

| Pattern | Purpose | Example |
|---------|---------|---------|
| Struct matching | Extract fields | `%Recipe{crop: crop} = recipe` |
| Clause ordering | First match wins | More specific clauses first |
| Guards | Additional conditions | `when id >= 1000` |
| Tuples | Multiple values | `{recipe, responsible}` |

### 3. Functional Composition

| Tool | Purpose | Example |
|------|---------|---------|
| Pipeline \| > | Chain transformations | `new() \|> set_crop() \|> diagnose()` |
| Pure functions | No side effects | `def set_crop(recipe, crop)` |
| List operations | Process collections | `Enum.slice()`, `Enum.at()` |
| Recursion | Iterate without loops | Process list head/tail |

### 4. Real-World Application

In AGROTIS, these concepts ensure:
- **Traceability**: Every transformation is recorded
- **Safety**: Original data never modified
- **Compliance**: Pattern matching validates business rules
- **Maintainability**: Clear, readable code flow

---

## Running the Exercises

### Execute All Exercises

```elixir
iex> Agrotis.Exercises.run_all()
```

### Run Individual Exercises

```elixir
# Level 1
iex> Agrotis.Exercises.exercise_1_1()
iex> Agrotis.Exercises.exercise_1_2()
iex> Agrotis.Exercises.exercise_1_3()

# Level 2
iex> Agrotis.Exercises.exercise_2_1()
iex> Agrotis.Exercises.exercise_2_2()
iex> Agrotis.Exercises.exercise_2_3()

# Level 3
iex> Agrotis.Exercises.exercise_3_1()
iex> Agrotis.Exercises.exercise_3_2()
```

---

## Further Reading

### Elixir Official Documentation
- [Pattern Matching](https://elixir-lang.org/getting-started/pattern-matching.html)
- [Structs](https://elixir-lang.org/getting-started/structs.html)
- [Pipe Operator](https://elixir-lang.org/getting-started/pipe-operator.html)
- [Functions](https://elixir-lang.org/getting-started/functions.html)

### Brazilian Agricultural Regulations
- Federal Law nº 6.894/1980 (Pesticides in Brazil)
- MAPA Resolution (Ministry of Agriculture)
- CREA Registration Requirements (Regional Council of Engineering)

### Functional Programming Concepts
- Immutability and Data Integrity
- Pure Functions and Side Effects
- Function Composition and Pipelines
- Pattern Matching and Destructuring

---

## Conclusion

AGROTIS demonstrates that Elixir's **functional paradigm** is not just academic - it solves real business problems in agricultural management. By combining **immutability**, **pattern matching**, and **pure functions**, we create software that is:

- ✅ **Reliable**: Data integrity guaranteed
- ✅ **Traceable**: Every transformation recorded
- ✅ **Compliant**: Business rules enforced via pattern matching
- ✅ **Maintainable**: Clear, readable code flow
- ✅ **Testable**: Pure functions produce predictable results

**Happy coding!** 🌾

---

*Last Updated: January 19, 2026*
*For Elixir 1.14+*
