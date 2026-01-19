defmodule Agrotis.Exercises.ART_TRTest do
  use ExUnit.Case

  alias Agrotis.Recipe.{Issuer, TechnicalResponsible}
  alias Agrotis.Exercises.ART_TR

  describe "Risk Classification - Pattern Matching" do
    test "Paraquat_X in RS is classified as high_risk" do
      recipe =
        Issuer.new_recipe(1)
        |> Issuer.prescribe_solution("Paraquat_X")
        |> Issuer.validate_state("RS")

      result = ART_TR.classify_risk(recipe)

      assert result == :high_risk
    end

    test "Paraquat_X in SC is classified as high_risk" do
      recipe =
        Issuer.new_recipe(2)
        |> Issuer.prescribe_solution("Paraquat_X")
        |> Issuer.validate_state("SC")

      result = ART_TR.classify_risk(recipe)

      assert result == :high_risk
    end

    test "Soybeans with Rust in PR is classified as medium_risk" do
      recipe =
        Issuer.new_recipe(3)
        |> Issuer.set_crop("Soybeans")
        |> Issuer.diagnose_problem("Asian Rust")
        |> Issuer.validate_state("PR")

      result = ART_TR.classify_risk(recipe)

      assert result == :medium_risk
    end

    test "Recipe in PR is classified as low_risk" do
      recipe =
        Issuer.new_recipe(4)
        |> Issuer.set_crop("Corn")
        |> Issuer.validate_state("PR")

      result = ART_TR.classify_risk(recipe)

      assert result == :low_risk
    end
  end

  describe "Supervision with Validation - Multi-clause" do
    test "Rejects Paraquat_X in any context" do
      recipe =
        Issuer.new_recipe(10)
        |> Issuer.prescribe_solution("Paraquat_X")
        |> Issuer.validate_state("SP")

      tr =
        TechnicalResponsible.new(
          "Dr. Silva",
          "12345/CREA-SP",
          "Agronomist"
        )

      result = ART_TR.supervise_with_validation(recipe, tr)

      assert match?({:error, _}, result)
    end

    test "Accepts Eucalyptus supervised by Forest Engineer" do
      recipe =
        Issuer.new_recipe(11)
        |> Issuer.set_crop("Eucalyptus")
        |> Issuer.validate_state("SP")

      tr =
        TechnicalResponsible.new(
          "Dr. Maria",
          "23456/CREA-SP",
          "Forest Engineer"
        )

      result = ART_TR.supervise_with_validation(recipe, tr)

      assert match?({:ok, _}, result)
    end

    test "Rejects Eucalyptus supervised by Agronomist without other rule" do
      recipe =
        Issuer.new_recipe(12)
        |> Issuer.set_crop("Eucalyptus")
        |> Issuer.validate_state("PR")

      tr =
        TechnicalResponsible.new(
          "Dr. Carlos",
          "45678/CREA-PR",
          "Agronomist"
        )

      result = ART_TR.supervise_with_validation(recipe, tr)

      # Agronomist supervising Eucalyptus returns error by specific clause
      # that rejects Eucalyptus without Forest Engineer
      assert match?({:error, _}, result)
    end
  end

  describe "ART History - Audit" do
    test "ART_History.new/1 creates empty history" do
      recipe = Issuer.new_recipe(20)

      history = ART_TR.ART_History.new(recipe)

      assert history.recipe.id == 20
      assert history.timeline == []
    end

    test "register_change adds entry to timeline" do
      initial_recipe = Issuer.new_recipe(21)

      history = ART_TR.ART_History.new(initial_recipe)

      tr =
        TechnicalResponsible.new(
          "Dr. João",
          "78901/CREA-PR",
          "Agronomist"
        )

      recipe_with_crop = Issuer.set_crop(initial_recipe, "Soybeans")

      updated_history =
        ART_TR.ART_History.register_change(
          history,
          tr,
          "Crop addition",
          recipe_with_crop
        )

      assert length(updated_history.timeline) == 1
      assert updated_history.recipe.crop == "Soybeans"
    end

    test "multiple changes are tracked in order" do
      initial_recipe = Issuer.new_recipe(22)

      history = ART_TR.ART_History.new(initial_recipe)

      tr1 =
        TechnicalResponsible.new(
          "Dr. Carlos",
          "45678/CREA-PR",
          "Agronomist"
        )

      tr2 =
        TechnicalResponsible.new(
          "Dr. Ana",
          "23456/CREA-PR",
          "Agronomist"
        )

      recipe_with_crop = Issuer.set_crop(initial_recipe, "Corn")
      recipe_with_problem = Issuer.diagnose_problem(recipe_with_crop, "Caterpillar")

      final_history =
        history
        |> ART_TR.ART_History.register_change(tr1, "Creation", initial_recipe)
        |> ART_TR.ART_History.register_change(tr1, "Crop", recipe_with_crop)
        |> ART_TR.ART_History.register_change(tr2, "Diagnosis", recipe_with_problem)

      assert length(final_history.timeline) == 3
      assert final_history.recipe.problem == "Caterpillar"
    end
  end
end
