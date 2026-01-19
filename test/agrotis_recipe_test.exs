defmodule Agrotis.RecipeTest do
  use ExUnit.Case
  doctest Agrotis.Recipe

  alias Agrotis.Recipe
  alias Agrotis.Recipe.{Issuer, RecipeValidator}

  describe "Immutability" do
    test "empty_recipe is not changed when we apply Map.put" do
      empty_recipe = %Recipe{id: 101}
      recipe_with_crop = Map.put(empty_recipe, :crop, "Soybeans")

      # Proof: the original is intact
      assert empty_recipe.crop == nil
      # The new one has the change
      assert recipe_with_crop.crop == "Soybeans"
    end

    test "multiple transformations create new instances" do
      recipe = %Recipe{id: 1}
      recipe1 = Map.put(recipe, :crop, "Corn")
      recipe2 = Map.put(recipe1, :problem, "Caterpillar")

      # All coexist with their respective states
      assert recipe.crop == nil and recipe.problem == nil
      assert recipe1.crop == "Corn" and recipe1.problem == nil
      assert recipe2.crop == "Corn" and recipe2.problem == "Caterpillar"
    end

    test "using syntax %{struct | field: value} is also immutable" do
      recipe = %Recipe{id: 2, crop: "Soybeans"}
      updated_recipe = %{recipe | crop: "Wheat"}

      assert recipe.crop == "Soybeans"
      assert updated_recipe.crop == "Wheat"
    end
  end

  describe "Issuer - Pipeline Operator" do
    test "new_recipe creates struct with id" do
      recipe = Issuer.new_recipe(100)

      assert recipe.id == 100
      assert recipe.crop == nil
      assert recipe.validated == false
    end

    test "set_crop adds the crop" do
      recipe = Issuer.new_recipe(1) |> Issuer.set_crop("Soybeans")

      assert recipe.crop == "Soybeans"
    end

    test "pipeline chains all operations correctly" do
      recipe =
        Issuer.new_recipe(2026)
        |> Issuer.set_crop("Corn")
        |> Issuer.diagnose_problem("Fall Armyworm")
        |> Issuer.prescribe_solution("Beta Insecticide")
        |> Issuer.validate_state("PR")

      assert recipe.id == 2026
      assert recipe.crop == "Corn"
      assert recipe.problem == "Fall Armyworm"
      assert recipe.solution == "Beta Insecticide"
      assert recipe.state == "PR"
      assert recipe.validated == true
    end

    test "validate_state returns validated: false for non-permitted state" do
      recipe =
        Issuer.new_recipe(1)
        |> Issuer.validate_state("SP")

      assert recipe.state == "SP"
      assert recipe.validated == false
    end

    test "validate_state returns validated: true for permitted state" do
      recipe =
        Issuer.new_recipe(1)
        |> Issuer.validate_state("MT")

      assert recipe.state == "MT"
      assert recipe.validated == true
    end
  end

  describe "Rebinding" do
    test "rebinding does not change previous variable if preserved" do
      recipe = %Recipe{id: 50}
      original = recipe

      recipe = %{recipe | crop: "Wheat"}
      recipe = %{recipe | problem: "Powdery Mildew"}

      # original remains intact
      assert original.crop == nil
      assert original.problem == nil

      # recipe has the changes
      assert recipe.crop == "Wheat"
      assert recipe.problem == "Powdery Mildew"
    end
  end

  describe "RecipeValidator - Pattern Matching" do
    test "Paraquat_X product is prohibited in RS" do
      result = RecipeValidator.validate(:soybeans, :asian_rust, "Paraquat_X", "RS")

      assert result == {:error, "Product prohibited by state legislation in Rio Grande do Sul."}
    end

    test "soybeans with asian rust in PR is valid" do
      result = RecipeValidator.validate(:soybeans, :asian_rust, "Beta Insecticide", "PR")

      assert result == {:ok, "Recipe valid for PR. Solution: Beta Insecticide"}
    end

    test "corn never has asian rust" do
      result = RecipeValidator.validate(:corn, :asian_rust, "Whatever", "SP")

      assert result == {:error, "Asian rust is not a registered target for Corn crop."}
    end

    test "catch-all allows other valid combinations" do
      result = RecipeValidator.validate(:wheat, :powdery_mildew, "Fungicide X", "MT")

      assert elem(result, 0) == :ok
      assert String.contains?(elem(result, 1), ["Wheat", "Powdery Mildew", "Fungicide X", "MT"])
    end

    test "Paraquat_X product prohibited takes precedence over catch-all" do
      # Even in a non-permitted state, the prohibited product pattern should match
      result = RecipeValidator.validate(:any, :any, "Paraquat_X", "RS")

      assert elem(result, 0) == :error
    end
  end

  describe "Complete integration" do
    test "complete: create, validate and process recipe" do
      final_recipe =
        Issuer.new_recipe(2026)
        |> Issuer.set_crop("Soybeans")
        |> Issuer.diagnose_problem("Asian Rust")
        |> Issuer.prescribe_solution("Premium Insecticide")
        |> Issuer.validate_state("PR")

      # Extract data for validation
      assert final_recipe.id == 2026
      assert final_recipe.crop == "Soybeans"
      assert final_recipe.validated == true

      # Validate with pattern matching
      validation =
        RecipeValidator.validate(
          :soybeans,
          :asian_rust,
          final_recipe.solution,
          final_recipe.state
        )

      assert elem(validation, 0) == :ok
    end
  end
end
