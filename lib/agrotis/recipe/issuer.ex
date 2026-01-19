defmodule Agrotis.Recipe.Issuer do
  @moduledoc """
  The Idiomatic Way: Pipeline Operator (|>)

  In Agrotis' daily work, you would probably chain these business rules.
  This module shows the combination
  Crop x Problem x Solution x State flowing through pure functions.

  ## Advantages of the Pipeline:

  - Readable code, linear flow of transformations
  - Easy to extend and maintain
  - Each function is pure (no side effects)
  - Natural composition of operations
  """

  alias Agrotis.Recipe

  @doc "Creates a new empty recipe with an ID"
  def new_recipe(id), do: %Recipe{id: id}

  @doc "Sets the crop of the recipe"
  def set_crop(recipe, crop) do
    # Returns a NEW struct with the updated crop
    # Syntax: %{old_structure | field: new_value}
    %{recipe | crop: crop}
  end

  @doc "Diagnoses the plantation problem"
  def diagnose_problem(recipe, problem) do
    %{recipe | problem: problem}
  end

  @doc "Prescribes the solution"
  def prescribe_solution(recipe, solution) do
    %{recipe | solution: solution}
  end

  @doc """
  Validates the state (UF) of the recipe.

  Rule: Only PR, MT and RS are permitted.
  """
  def validate_state(recipe, state) do
    if state in ["PR", "MT", "RS"] do
      %{recipe | state: state, validated: true}
    else
      # If the state is not permitted, we invalidate it
      %{recipe | state: state, validated: false}
    end
  end

  @doc """
  Idiomatic example: using the pipeline operator (|>) to chain operations.

  This is the preferred style in Elixir. The operator |> passes the result
  of the previous expression as the first argument of the next function.

  ## Example:

      iex> Agrotis.Recipe.Issuer.example_pipeline()
  """
  def example_pipeline do
    final_recipe =
      new_recipe(2026)
      |> set_crop("Corn")
      |> diagnose_problem("Fall Armyworm")
      |> prescribe_solution("Beta Insecticide")
      |> validate_state("PR")

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXAMPLE 3: PIPELINE OPERATOR (|>)")
    IO.puts(String.duplicate("=", 70))
    IO.inspect(final_recipe, label: "Final Recipe")

    final_recipe
  end
end
