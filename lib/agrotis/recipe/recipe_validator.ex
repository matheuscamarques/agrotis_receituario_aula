defmodule Agrotis.Recipe.RecipeValidator do
  @moduledoc """
  Pattern Matching in Recipe Validation

  Pattern matching is the heart of Elixir. It allows:
  - Destructuring complex data
  - Implementing conditional logic elegantly
  - Avoiding nested if/else statements
  - Capturing and validating specific structures

  ## Validation Strategy

  1. Specific rules (more restrictive) come first
  2. Catch-all (generic pattern) comes last
  3. Each clause is a new function with the same name

  Elixir tests the clauses from top to bottom until it finds a match.
  """

  @doc """
  Validates a recipe based on specific criteria.

  The order of clauses matters! The most specific ones should come first.

  ## Examples:

      iex> RecipeValidator.validate(:soybeans, :asian_rust, "Beta Insecticide", "PR")
      {:ok, "Recipe valid for PR. Solution: Beta Insecticide"}

      iex> RecipeValidator.validate(:corn, :asian_rust, "Anything", "RS")
      {:error, "Asian rust is not a registered target for Corn crop."}

      iex> RecipeValidator.validate(:wheat, :powdery_mildew, "Fungicide X", "MT")
      {:ok, "Recipe issued: Wheat / Powdery Mildew / Fungicide X / MT"}
  """

  # Rule 1: Prohibited Product - More specific, comes first
  def validate(_crop, _problem, "Paraquat_X", "RS") do
    {:error, "Product prohibited by state legislation in Rio Grande do Sul."}
  end

  # Rule 2: Soybeans with Asian Rust in PR - Very specific
  def validate(:soybeans, :asian_rust, solution, "PR") do
    {:ok, "Recipe valid for PR. Solution: #{solution}"}
  end

  # Rule 3: Corn does NOT have this problem
  def validate(:corn, :asian_rust, _solution, _state) do
    {:error, "Asian rust is not a registered target for Corn crop."}
  end

  # Rule 4: Catch-all - Generic pattern (less specific, comes last)
  def validate(crop, problem, solution, state) do
    {:ok, "Recipe issued: #{capitalize_atom(crop)} / #{capitalize_atom(problem)} / #{solution} / #{state}"}
  end

  @doc false
  defp capitalize_atom(atom) when is_atom(atom) do
    atom
    |> Atom.to_string()
    |> String.capitalize()
  end

  defp capitalize_atom(string) when is_binary(string), do: string

  @doc """
  Executes validation examples with pattern matching.
  """
  def example_pattern_matching do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXAMPLE 5: PATTERN MATCHING")
    IO.puts(String.duplicate("=", 70))

    # Test 1: Soybeans with Asian Rust in PR ✓
    result1 = validate(:soybeans, :asian_rust, "Beta Insecticide", "PR")
    IO.inspect(result1, label: "Test 1: Soybeans + Asian Rust in PR")

    # Test 2: Corn with Asian Rust ✗
    result2 = validate(:corn, :asian_rust, "Whatever", "RS")
    IO.inspect(result2, label: "Test 2: Corn + Asian Rust in RS")

    # Test 3: Wheat with Powdery Mildew in MT ✓ (generic)
    result3 = validate(:wheat, :powdery_mildew, "Fungicide Y", "MT")
    IO.inspect(result3, label: "Test 3: Wheat + Powdery Mildew in MT (Generic)")

    # Test 4: Prohibited product in RS ✗
    result4 = validate(:soybeans, :asian_rust, "Paraquat_X", "RS")
    IO.inspect(result4, label: "Test 4: Prohibited Product in RS")

    IO.puts("""
    💡 Observations about Pattern Matching:

    1. Order matters! More specific clauses come first.
    2. Elixir tests from top to bottom until it finds a match.
    3. Generic patterns (with _) should come last.
    4. This avoids nested if/else statements and makes code more readable.
    """)
  end
end
