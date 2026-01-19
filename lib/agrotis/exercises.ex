defmodule Agrotis.Exercises do
  @moduledoc """
  Proposed Exercises and Solutions

  This module contains exercises for you to practice the concepts of
  Pattern Matching and Immutability in Elixir.

  ## How to Use

  1. Try to solve the exercises on your own
  2. Compare with the solutions provided in this module
  3. Experiment with modifying and extending the solutions

  ## Difficulty Levels

  - 🟢 Level 1 (Basic): Understanding of fundamental concepts
  - 🟡 Level 2 (Intermediate): Practical application with small extensions
  - 🔴 Level 3 (Advanced): Creation of new features
  """

  alias Agrotis.Recipe
  alias Agrotis.Recipe.{Issuer, RecipeValidator}

  # ============================================================================
  # LEVEL 1: BASIC
  # ============================================================================

  @doc """
  ## 🟢 Exercise 1.1: Create a recipe with all transformations

  **Problem:**
  Create a recipe with ID 2026, crop "Wheat", problem "Powdery Mildew",
  solution "Fungicide Z" and state "RS", validated.

  **Solution:**
  """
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

  @doc """
  ## 🟢 Exercise 1.2: Prove immutability

  **Problem:**
  Create a recipe, save a reference, apply transformations,
  and show that the original reference is intact.

  **Solution:**
  """
  def exercise_1_2 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 1.2: PROVING IMMUTABILITY")
    IO.puts(String.duplicate("=", 70))

    # Save the original reference
    original_recipe = %Recipe{id: 100, crop: "Soybeans"}
    saved_reference = original_recipe

    # Apply transformations
    transformed_recipe = %{original_recipe | problem: "Rust"}
    transformed_recipe = %{transformed_recipe | solution: "Insecticide"}

    IO.inspect(saved_reference, label: "Original Reference (Intact)")
    IO.inspect(transformed_recipe, label: "Transformed Recipe")

    # Verify:
    if saved_reference.problem == nil and saved_reference.solution == nil do
      IO.puts("✅ PROVEN: The original reference was not changed!")
    else
      IO.puts("❌ ERROR: Something changed in the original reference!")
    end
  end

  @doc """
  ## 🟢 Exercise 1.3: Simple pattern matching

  **Problem:**
  Implement a function `is_valid?/1` that returns true if the recipe
  is validated (validated: true), false otherwise.

  **Solution:**
  """
  def is_valid?(%Recipe{validated: true}), do: true
  def is_valid?(%Recipe{validated: false}), do: false

  def exercise_1_3 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 1.3: SIMPLE PATTERN MATCHING")
    IO.puts(String.duplicate("=", 70))

    valid_recipe = Issuer.new_recipe(1) |> Issuer.validate_state("PR")
    invalid_recipe = Issuer.new_recipe(2) |> Issuer.validate_state("SP")

    IO.inspect(is_valid?(valid_recipe), label: "Validated recipe")
    IO.inspect(is_valid?(invalid_recipe), label: "Not validated recipe")
  end

  # ============================================================================
  # LEVEL 2: INTERMEDIATE
  # ============================================================================

  @doc """
  ## 🟡 Exercise 2.1: Extend the Issuer with new function

  **Problem:**
  Add an `add_recommended_dose/2` function to the Issuer that:
  - Receives a recipe and a dose (number)
  - Returns the recipe updated with a `:dose` field
  - Validates that the dose is > 0

  **Solution:**
  """
  def add_recommended_dose(recipe, dose) when is_number(dose) and dose > 0 do
    %{recipe | solution: "#{recipe.solution} (Dose: #{dose}L/ha)"}
  end

  def add_recommended_dose(_recipe, _dose) do
    raise ArgumentError, "Dose must be a positive number"
  end

  def exercise_2_1 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 2.1: EXTEND THE ISSUER")
    IO.puts(String.duplicate("=", 70))

    recipe =
      Issuer.new_recipe(2026)
      |> Issuer.set_crop("Corn")
      |> Issuer.diagnose_problem("Fall Armyworm")
      |> Issuer.prescribe_solution("Insecticide X")
      |> add_recommended_dose(2.5)

    IO.inspect(recipe, label: "Recipe with Dose")
    recipe
  end

  @doc """
  ## 🟡 Exercise 2.2: Extend the Validator

  **Problem:**
  Implement new validation rules:
  - If crop is "Cotton" AND state is "SP", the recipe is validated
  - If crop is "Sugarcane" AND state is "RJ", the recipe is denied

  **Solution:**
  """
  def validate_extended(:cotton, _problem, _solution, "SP") do
    {:ok, "Cotton in SP is automatically validated"}
  end

  def validate_extended(:sugarcane, _problem, _solution, "RJ") do
    {:error, "Sugarcane is not permitted in RJ (state legislation)"}
  end

  # Delegate to the original validator for other cases
  def validate_extended(crop, problem, solution, state) do
    RecipeValidator.validate(crop, problem, solution, state)
  end

  def exercise_2_2 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 2.2: EXTEND THE VALIDATOR")
    IO.puts(String.duplicate("=", 70))

    test1 = validate_extended(:cotton, :any, "Any Insecticide", "SP")
    test2 = validate_extended(:sugarcane, :any, "Any Herbicide", "RJ")
    test3 = validate_extended(:soybeans, :asian_rust, "Insecticide", "PR")

    IO.inspect(test1, label: "Test 1: Cotton in SP")
    IO.inspect(test2, label: "Test 2: Sugarcane in RJ")
    IO.inspect(test3, label: "Test 3: Soybeans + Asian Rust in PR")
  end

  @doc """
  ## 🟡 Exercise 2.3: Use Guards in Pattern Matching

  **Problem:**
  Create a function that validates the recipe only if the ID is >= 1000

  **Solution:**
  """
  def validate_premium_recipe(%Recipe{id: id, validated: true}) when id >= 1000 do
    {:ok, "Premium recipe validated"}
  end

  def validate_premium_recipe(%Recipe{id: id}) when id < 1000 do
    {:error, "ID must be >= 1000 for premium recipe"}
  end

  def validate_premium_recipe(%Recipe{validated: false}) do
    {:error, "Recipe is not validated"}
  end

  def exercise_2_3 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 2.3: PATTERN MATCHING WITH GUARDS")
    IO.puts(String.duplicate("=", 70))

    premium_recipe = Issuer.new_recipe(1500) |> Issuer.validate_state("PR")
    normal_recipe = Issuer.new_recipe(500) |> Issuer.validate_state("PR")

    IO.inspect(validate_premium_recipe(premium_recipe), label: "ID >= 1000 and validated")
    IO.inspect(validate_premium_recipe(normal_recipe), label: "ID < 1000")
  end

  # ============================================================================
  # LEVEL 3: ADVANCED
  # ============================================================================

  @doc """
  ## 🔴 Exercise 3.1: History of Transformations

  **Problem:**
  Create a structure that saves each transformation of a recipe.
  Implement a history and a rollback.

  **Solution:**
  """
  defmodule RecipeHistory do
    @moduledoc false
    defstruct [:recipes, :current_index]

    def new do
      %RecipeHistory{recipes: [], current_index: -1}
    end

    def add_state(history, recipe) do
      # Remove "future" states if we navigate back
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

  def exercise_3_1 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 3.1: HISTORY OF TRANSFORMATIONS")
    IO.puts(String.duplicate("=", 70))

    # Create history and add states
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

    IO.inspect(RecipeHistory.current_state(history), label: "Current State")

    # Go back one step
    history_back = RecipeHistory.go_back(history)
    IO.inspect(RecipeHistory.current_state(history_back), label: "After Going Back")

    # Go forward
    history_forward = RecipeHistory.go_forward(history_back)
    IO.inspect(RecipeHistory.current_state(history_forward), label: "After Going Forward")
  end

  @doc """
  ## 🔴 Exercise 3.2: Transformations with Side Effects

  **Problem:**
  Implement an "audit" system that logs each transformation.

  **Solution:**
  """
  defmodule RecipeAudit do
    @moduledoc false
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

    def diagnose_problem(audit, problem) do
      new_recipe = Issuer.diagnose_problem(audit.recipe, problem)
      new_log = "Problem diagnosed: #{problem}"

      %{
        audit
        | recipe: new_recipe,
          logs: audit.logs ++ [new_log]
      }
    end

    def prescribe_solution(audit, solution) do
      new_recipe = Issuer.prescribe_solution(audit.recipe, solution)
      new_log = "Solution prescribed: #{solution}"

      %{
        audit
        | recipe: new_recipe,
          logs: audit.logs ++ [new_log]
      }
    end

    def validate_state(audit, state) do
      new_recipe = Issuer.validate_state(audit.recipe, state)
      new_log = "State validated: #{state} (validated: #{new_recipe.validated})"

      %{
        audit
        | recipe: new_recipe,
          logs: audit.logs ++ [new_log]
      }
    end

    def report(audit) do
      IO.puts("\n" <> String.duplicate("━", 70))
      IO.puts("COMPLETE AUDIT")
      IO.puts(String.duplicate("━", 70))

      Enum.each(audit.logs, fn log ->
        IO.puts("  📝 #{log}")
      end)

      IO.puts(String.duplicate("━", 70))
      IO.inspect(audit.recipe, label: "Final Recipe")
    end
  end

  def exercise_3_2 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE 3.2: AUDIT SYSTEM")
    IO.puts(String.duplicate("=", 70))

    audit =
      RecipeAudit.new(2026)
      |> RecipeAudit.set_crop("Corn")
      |> RecipeAudit.diagnose_problem("Fall Armyworm")
      |> RecipeAudit.prescribe_solution("Beta Insecticide")
      |> RecipeAudit.validate_state("PR")

    RecipeAudit.report(audit)
  end

  # ============================================================================
  # FUNCTION TO RUN ALL EXERCISES
  # ============================================================================

  @doc """
  Executes all exercises in sequence.
  """
  def run_all do
    IO.puts("\n\n")
    IO.puts(String.duplicate("█", 70))
    IO.puts("EXERCISES: PATTERN MATCHING AND IMMUTABILITY")
    IO.puts(String.duplicate("█", 70))

    # Level 1
    exercise_1_1()
    exercise_1_2()
    exercise_1_3()

    # Level 2
    exercise_2_1()
    exercise_2_2()
    exercise_2_3()

    # Level 3
    exercise_3_1()
    exercise_3_2()

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("END OF EXERCISES")
    IO.puts(String.duplicate("=", 70) <> "\n")
  end
end
