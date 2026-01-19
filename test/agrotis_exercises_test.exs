defmodule Agrotis.ExercisesTest do
  use ExUnit.Case

  alias Agrotis.Exercises
  alias Agrotis.Exercises.{RecipeAudit, RecipeHistory}

  describe "Level 1 - Basic" do
    test "exercise 1.1: create recipe with all transformations" do
      recipe = Exercises.exercise_1_1()

      assert recipe.id == 2026
      assert recipe.crop == "Wheat"
      assert recipe.problem == "Powdery Mildew"
      assert recipe.solution == "Fungicide Z"
      assert recipe.state == "RS"
      assert recipe.validated == true
    end

    test "exercise 1.2: proof of immutability" do
      # We just verify that the function executes without errors
      Exercises.exercise_1_2()
    end

    test "exercise 1.3: pattern matching - is_valid?" do
      valid_recipe = %Agrotis.Recipe{validated: true}
      invalid_recipe = %Agrotis.Recipe{validated: false}

      assert Exercises.is_valid?(valid_recipe) == true
      assert Exercises.is_valid?(invalid_recipe) == false
    end
  end

  describe "Level 2 - Intermediate" do
    test "exercise 2.1: add recommended dose with guard" do
      recipe =
        %Agrotis.Recipe{id: 1, solution: "Insecticide X"}
        |> Exercises.add_recommended_dose(2.5)

      assert String.contains?(recipe.solution, "2.5L/ha")
    end

    test "exercise 2.1: rejects invalid dose" do
      recipe = %Agrotis.Recipe{id: 1, solution: "Insecticide X"}

      assert_raise ArgumentError, fn ->
        Exercises.add_recommended_dose(recipe, 0)
      end

      assert_raise ArgumentError, fn ->
        Exercises.add_recommended_dose(recipe, -1)
      end
    end

    test "exercise 2.2: extended validator - cotton in SP" do
      result = Exercises.validate_extended(:cotton, :any, "Any", "SP")

      assert elem(result, 0) == :ok
      assert String.contains?(elem(result, 1), "Cotton")
    end

    test "exercise 2.2: extended validator - sugarcane in RJ" do
      result = Exercises.validate_extended(:sugarcane, :any, "Any", "RJ")

      assert elem(result, 0) == :error
      assert String.contains?(elem(result, 1), "Sugarcane")
    end

    test "exercise 2.2: delegates to original validator" do
      result = Exercises.validate_extended(:soybeans, :asian_rust, "Insecticide", "PR")

      assert elem(result, 0) == :ok
    end

    test "exercise 2.3: validate premium recipe - success" do
      recipe = Agrotis.Recipe.Issuer.new_recipe(1500) |> Agrotis.Recipe.Issuer.validate_state("PR")
      result = Exercises.validate_premium_recipe(recipe)

      assert elem(result, 0) == :ok
    end

    test "exercise 2.3: validate premium recipe - low ID" do
      recipe = Agrotis.Recipe.Issuer.new_recipe(500) |> Agrotis.Recipe.Issuer.validate_state("PR")
      result = Exercises.validate_premium_recipe(recipe)

      assert elem(result, 0) == :error
      assert String.contains?(elem(result, 1), "1000")
    end

    test "exercise 2.3: validate premium recipe - not validated" do
      recipe = Agrotis.Recipe.Issuer.new_recipe(2000)
      result = Exercises.validate_premium_recipe(recipe)

      assert elem(result, 0) == :error
    end
  end

  describe "Level 3 - Advanced" do
    test "exercise 3.1: history - add and recover states" do
      history =
        RecipeHistory.new()
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 1})
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 2})

      state = RecipeHistory.current_state(history)
      assert state.id == 2
    end

    test "exercise 3.1: history - go back" do
      history =
        RecipeHistory.new()
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 1})
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 2})
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 3})
        |> RecipeHistory.go_back()

      state = RecipeHistory.current_state(history)
      assert state.id == 2
    end

    test "exercise 3.1: history - go forward" do
      history =
        RecipeHistory.new()
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 1})
        |> RecipeHistory.add_state(%Agrotis.Recipe{id: 2})
        |> RecipeHistory.go_back()
        |> RecipeHistory.go_forward()

      state = RecipeHistory.current_state(history)
      assert state.id == 2
    end

    test "exercise 3.2: audit - creates new with log" do
      audit = RecipeAudit.new(100)

      assert audit.recipe.id == 100
      assert length(audit.logs) == 1
      assert String.contains?(List.first(audit.logs), "ID: 100")
    end

    test "exercise 3.2: audit - tracks transformations" do
      audit =
        RecipeAudit.new(100)
        |> RecipeAudit.set_crop("Soybeans")
        |> RecipeAudit.diagnose_problem("Rust")

      assert audit.recipe.crop == "Soybeans"
      assert audit.recipe.problem == "Rust"
      assert length(audit.logs) == 3
      assert Enum.any?(audit.logs, fn log -> String.contains?(log, "Soybeans") end)
      assert Enum.any?(audit.logs, fn log -> String.contains?(log, "Rust") end)
    end
  end

  describe "Integration of Exercises" do
    test "complete flow of exercise 1.1 produces valid recipe" do
      recipe = Exercises.exercise_1_1()

      # Validate the recipe with pattern matching
      result = Agrotis.Recipe.RecipeValidator.validate(
        :wheat,
        :powdery_mildew,
        recipe.solution,
        recipe.state
      )

      assert elem(result, 0) == :ok
    end

    test "exercise 2.1 with valid dose follows pipeline" do
      recipe = Exercises.exercise_2_1()
      assert String.contains?(recipe.solution, "L/ha")
    end

    test "exercise 3.2 complete audit" do
      audit =
        RecipeAudit.new(2026)
        |> RecipeAudit.set_crop("Corn")
        |> RecipeAudit.diagnose_problem("Caterpillar")
        |> RecipeAudit.prescribe_solution("Insecticide")
        |> RecipeAudit.validate_state("PR")

      assert length(audit.logs) == 5
      assert audit.recipe.validated == true
    end
  end
end
