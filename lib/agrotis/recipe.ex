defmodule Agrotis.Recipe do
  @moduledoc """
  # Class: Pattern Matching and Immutability in Elixir

  Immutability in Elixir is perfect for guaranteeing the integrity of
  critical documents like an agronomic recipe, where traceability of each step
  (which crop was added, which problem identified) is essential.

  ## Concepts Covered

  1. **Structs and Initial Values** - Defining the data format
  2. **Immutability in Practice** - Creating copies instead of modifying
  3. **Pipeline Operator (|>)** - Chaining transformations
  4. **Rebinding** - Variable reassignment
  5. **Pattern Matching** - Capturing specific data patterns

  ## Scenario: The Recipe Pipeline

  Imagine that the process of creating a recipe is a data transformation.
  You don't "change" the recipe; you evolve the data through functions.

  In this module, we will learn how to:
  - Maintain traceability of each transformation
  - Avoid race conditions with multiple threads
  - Eliminate an entire class of common bugs
  """

  # ============================================================================
  # PART 1: THE DATA STRUCTURE (STRUCT)
  # ============================================================================

  @doc """
  Struct that defines the format of an agronomic recipe.

  Fields:
    - `:id` - Unique recipe identifier
    - `:crop` - Type of plant (e.g., "Soybeans", "Corn")
    - `:problem` - Identified problem (e.g., "Asian Rust")
    - `:solution` - Prescribed solution (e.g., "Beta Insecticide")
    - `:state` - State where applied (e.g., "PR", "MT", "RS")
    - `:validated` - Flag indicating if the recipe was validated (default: false)
  """
  defstruct [:id, :crop, :problem, :solution, :state, validated: false]

  # ============================================================================
  # PART 2: THE CONCEPT OF IMMUTABILITY IN PRACTICE
  # ============================================================================

  @doc """
  Example 1: Demonstrates that adding a crop does not alter the original variable.

  This is the fundamental concept: in Elixir, we do not alter data "in-place".
  Instead, we create new copies with the changes.

  ## Example:

      iex> Agrotis.Recipe.example_immutability()
      :ok
  """
  def example_immutability do
    # 1. We create the initial state (Empty)
    empty_recipe = %Agrotis.Recipe{id: 101}

    # 2. Attempt to "alter" (actually, a copy is created)
    recipe_with_crop = Map.put(empty_recipe, :crop, "Soybeans")

    # 3. Adding the Problem to the NEW structure
    recipe_with_problem = Map.put(recipe_with_crop, :problem, "Asian Rust")

    # PROOF OF IMMUTABILITY:
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXAMPLE 1: IMMUTABILITY")
    IO.puts(String.duplicate("=", 70))

    IO.inspect(empty_recipe, label: "Original (Intact)")
    IO.inspect(recipe_with_problem, label: "New Version")

    IO.puts("""
    💡 Note:
    "If an error occurs in problem validation,
    I still have the recipe_with_crop intact in memory.
    Nothing was lost or corrupted."
    """)

    :ok
  end




  # ============================================================================
  # COMPLETE DEMONSTRATION FUNCTION
  # ============================================================================

  @doc """
  Executes all class examples in sequence.

  ## Example:

      iex> Agrotis.Recipe.run_complete_class()
  """
  def run_complete_class do
    IO.puts("\n\n")
    IO.puts(String.duplicate("█", 70))
    IO.puts("COMPLETE CLASS: PATTERN MATCHING AND IMMUTABILITY IN ELIXIR")
    IO.puts(String.duplicate("█", 70))

    example_immutability()
    Agrotis.Recipe.Issuer.example_pipeline()
    Agrotis.Recipe.Rebinding.example_rebinding()
    Agrotis.Recipe.RecipeValidator.example_pattern_matching()

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("END OF CLASS")
    IO.puts(String.duplicate("=", 70) <> "\n")
  end
end
