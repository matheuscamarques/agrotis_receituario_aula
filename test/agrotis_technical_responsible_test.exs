defmodule Agrotis.TechnicalResponsibleTest do
  use ExUnit.Case

  alias Agrotis.Recipe.{Issuer, TechnicalResponsible}

  describe "TechnicalResponsible - Creation" do
    test "new/4 creates a TR with valid data" do
      tr = TechnicalResponsible.new(
        "Dr. Carlos Silva",
        "45678/CREA-PR",
        "Agronomist",
        "carlos@agrotis.com"
      )

      assert tr.name == "Dr. Carlos Silva"
      assert tr.crea_number == "45678/CREA-PR"
      assert tr.profession == "Agronomist"
      assert tr.email == "carlos@agrotis.com"
      assert is_struct(tr.signature_date, Date)
    end

    test "new/3 creates a TR without email" do
      tr = TechnicalResponsible.new(
        "Dr. João Santos",
        "12345/CREA-SP",
        "Forest Engineer"
      )

      assert tr.name == "Dr. João Santos"
      assert tr.email == nil
    end
  end

  describe "TechnicalResponsible - Supervision" do
    test "supervise/2 associates a TR with a recipe" do
      tr = TechnicalResponsible.new(
        "Dr. Carlos",
        "45678/CREA-PR",
        "Agronomist"
      )

      recipe = Issuer.new_recipe(100) |> Issuer.validate_state("PR")
      {supervised_recipe, tr_result} = TechnicalResponsible.supervise(recipe, tr)

      assert tr_result == tr
      assert supervised_recipe.validated == true
    end
  end

  describe "TechnicalResponsible - Profession Validation" do
    test "validate_art accepts Agronomist" do
      tr = TechnicalResponsible.new(
        "Dr. Carlos",
        "45678/CREA-PR",
        "Agronomist"
      )

      recipe = Issuer.new_recipe(100) |> Issuer.validate_state("PR")
      result = TechnicalResponsible.validate_art(recipe, tr)

      assert match?({:ok, _}, result)
    end

    test "validate_art rejects invalid profession" do
      tr = TechnicalResponsible.new(
        "Dr. Silva",
        "45678/CREA-PR",
        "Lawyer"
      )

      recipe = Issuer.new_recipe(100) |> Issuer.validate_state("PR")
      result = TechnicalResponsible.validate_art(recipe, tr)

      assert match?({:error, _}, result)
    end
  end

  describe "TechnicalResponsible - CREA Validation" do
    test "validate_art accepts valid CREA format" do
      tr = TechnicalResponsible.new(
        "Dr. João",
        "12345/CREA-SP",
        "Agronomist"
      )

      recipe = Issuer.new_recipe(101) |> Issuer.validate_state("SP")
      result = TechnicalResponsible.validate_art(recipe, tr)

      assert match?({:ok, _}, result)
    end

    test "validate_art rejects invalid CREA format" do
      tr = TechnicalResponsible.new(
        "Dr. Silva",
        "INVALID-CREA",
        "Agronomist"
      )

      recipe = Issuer.new_recipe(102) |> Issuer.validate_state("PR")
      result = TechnicalResponsible.validate_art(recipe, tr)

      assert match?({:error, _}, result)
    end
  end

  describe "TechnicalResponsible - Crop Validation" do
    test "Forest Engineer can supervise Eucalyptus" do
      tr = TechnicalResponsible.new(
        "Dr. Maria",
        "23456/CREA-SP",
        "Forest Engineer"
      )

      recipe =
        Issuer.new_recipe(200)
        |> Issuer.set_crop("Eucalyptus")
        |> Issuer.validate_state("SP")

      result = TechnicalResponsible.validate_art(recipe, tr)

      assert match?({:ok, _}, result)
    end

    test "Agronomist can supervise any crop" do
      tr = TechnicalResponsible.new(
        "Dr. Carlos",
        "45678/CREA-PR",
        "Agronomist"
      )

      recipe =
        Issuer.new_recipe(201)
        |> Issuer.set_crop("Corn")
        |> Issuer.validate_state("PR")

      result = TechnicalResponsible.validate_art(recipe, tr)

      assert match?({:ok, _}, result)
    end
  end

  describe "TechnicalResponsible - Risk Evaluation" do
    test "evaluate_risks identifies Paraquat_X in RS" do
      tr = TechnicalResponsible.new(
        "Dr. Silva",
        "45678/CREA-RS",
        "Agronomist"
      )

      recipe =
        Issuer.new_recipe(300)
        |> Issuer.prescribe_solution("Paraquat_X")
        |> Issuer.validate_state("RS")

      result = TechnicalResponsible.evaluate_risks(recipe, tr)

      assert match?({:warning, _msg}, result)
    end

    test "evaluate_risks identifies no risks in safe combination" do
      tr = TechnicalResponsible.new(
        "Dr. Carlos",
        "45678/CREA-PR",
        "Agronomist"
      )

      recipe =
        Issuer.new_recipe(301)
        |> Issuer.set_crop("Corn")
        |> Issuer.prescribe_solution("Beta Insecticide")
        |> Issuer.validate_state("PR")

      result = TechnicalResponsible.evaluate_risks(recipe, tr)

      assert match?({:ok, _msg}, result)
    end
  end
end
