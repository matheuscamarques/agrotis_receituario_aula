defmodule Agrotis.Exercises.ART_TR do
  @moduledoc """
  Advanced Exercises: ART (Technical Responsibility Note) and TR (Technical Responsible)

  These exercises explore regulatory compliance patterns and technical traceability,
  essential in Brazilian agricultural legislation.

  ## Normative Reference

  - Federal Law nº 6.894/1980 (Regulates pesticides)
  - MAPA Resolution nº 344/2023 (Inspection in properties)
  - CREA: Regional Council of Engineering and Agronomy
  """

  alias Agrotis.Recipe.{Issuer, TechnicalResponsible}

  # ============================================================================
  # EXERCISE 1: CREATE TECHNICAL RESPONSIBLE WITH PATTERN MATCHING
  # ============================================================================

  @doc """
  ## 🔴 Exercise ART.1: Create and Validate Technical Responsible

  **Problem:**
  Implement a function that validates if a Technical Responsible is able
  to supervise recipes in a given state.

  **Rules:**
  - Agronomist: Authorized in all states
  - Forest Engineer: Authorized only in SP, PR, SC, RS
  - CREA must be in the format: XXXXX/CREA-UF
  """
  def exercise_art_1 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE ART.1: VALIDATION OF TECHNICAL RESPONSIBLE")
    IO.puts(String.duplicate("=", 70))

    # Create Technical Responsibles
    agronomist = TechnicalResponsible.new(
      "Dr. Carlos Silva",
      "45678/CREA-PR",
      "Agronomist",
      "carlos@agrotis.com"
    )

    forest_engineer = TechnicalResponsible.new(
      "Dr. Maria Santos",
      "12345/CREA-SP",
      "Forest Engineer",
      "maria@agrotis.com"
    )

    IO.inspect(agronomist, label: "Agronomist")
    IO.inspect(forest_engineer, label: "Forest Engineer")

    # Validate in different contexts
    recipe_pr = Issuer.new_recipe(1) |> Issuer.validate_state("PR")
    recipe_sp = Issuer.new_recipe(2) |> Issuer.validate_state("SP")
    _recipe_sc = Issuer.new_recipe(3) |> Issuer.validate_state("SC")

    IO.puts("\n✅ Agronomist in PR:")
    IO.inspect(TechnicalResponsible.validate_art(recipe_pr, agronomist))

    IO.puts("\n✅ Forest Engineer in SP:")
    IO.inspect(TechnicalResponsible.validate_art(recipe_sp, forest_engineer))
  end

  # ============================================================================
  # EXERCISE 2: PATTERN MATCHING FOR RISK PROFILE
  # ============================================================================

  @doc """
  ## 🔴 Exercise ART.2: Classify Recipe Risk

  **Problem:**
  Create a function that classifies recipes into risk levels:
  - 🟢 LOW: Common solution, permitted crop
  - 🟡 MEDIUM: Moderate regional restrictions
  - 🔴 HIGH: Prohibited products or crops with critical problems
  """
  def classify_risk(%{solution: "Paraquat_X", state: state}) when state in ["RS", "SC"] do
    :high_risk
  end

  def classify_risk(%{crop: "Soybeans", problem: "Asian Rust", state: "PR"}) do
    :medium_risk
  end

  def classify_risk(%{crop: _crop, problem: _problem, state: state})
      when state in ["PR", "SP", "MG"] do
    :low_risk
  end

  def classify_risk(_recipe) do
    :medium_risk
  end

  def exercise_art_2 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE ART.2: RISK CLASSIFICATION")
    IO.puts(String.duplicate("=", 70))

    recipe1 =
      Issuer.new_recipe(101)
      |> Issuer.set_crop("Soybeans")
      |> Issuer.diagnose_problem("Asian Rust")
      |> Issuer.prescribe_solution("Beta Insecticide")
      |> Issuer.validate_state("PR")

    recipe2 =
      Issuer.new_recipe(102)
      |> Issuer.set_crop("Wheat")
      |> Issuer.diagnose_problem("Powdery Mildew")
      |> Issuer.prescribe_solution("Paraquat_X")
      |> Issuer.validate_state("RS")

    IO.inspect(classify_risk(recipe1), label: "Recipe 1 - Soybeans in PR")
    IO.inspect(classify_risk(recipe2), label: "Recipe 2 - Wheat with Paraquat in RS")
  end

  # ============================================================================
  # EXERCISE 3: SUPERVISION WITH MULTI-CLAUSE PATTERN MATCHING
  # ============================================================================

  @doc """
  ## 🔴 Exercise ART.3: Supervise with Multi-Clause Validations

  **Problem:**
  Implement a function that supervises recipes with specific rules:
  - If product is Paraquat_X: Reject
  - If crop is Eucalyptus: Requires Forest Engineer
  - If state is RS: Requires experienced Agronomist
  """
  def supervise_with_validation(%{solution: "Paraquat_X"}, _responsible) do
    {:error, "Paraquat_X cannot be supervised in this system"}
  end

  def supervise_with_validation(
        %{crop: "Eucalyptus"} = recipe,
        %{profession: "Forest Engineer"} = responsible
      ) do
    {supervised_recipe, _} = TechnicalResponsible.supervise(recipe, responsible)
    {:ok, supervised_recipe}
  end

  def supervise_with_validation(
        %{crop: "Eucalyptus"} = _recipe,
        _responsible
      ) do
    {:error, "Eucalyptus requires supervision by Forest Engineer"}
  end

  def supervise_with_validation(%{state: "RS"} = recipe, responsible) do
    case TechnicalResponsible.validate_art(recipe, responsible) do
      {:ok, _msg} ->
        {supervised_recipe, _} = TechnicalResponsible.supervise(recipe, responsible)
        {:ok, supervised_recipe}

      {:error, msg} ->
        {:error, "Validation failed in RS: #{msg}"}
    end
  end

  def supervise_with_validation(recipe, responsible) do
    {supervised_recipe, _} = TechnicalResponsible.supervise(recipe, responsible)
    {:ok, supervised_recipe}
  end

  def exercise_art_3 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE ART.3: SUPERVISION WITH VALIDATIONS")
    IO.puts(String.duplicate("=", 70))

    responsible = TechnicalResponsible.new(
      "Dr. João Pedro",
      "78901/CREA-PR",
      "Agronomist"
    )

    normal_recipe =
      Issuer.new_recipe(201)
      |> Issuer.set_crop("Corn")
      |> Issuer.diagnose_problem("Fall Armyworm")
      |> Issuer.prescribe_solution("Beta Insecticide")
      |> Issuer.validate_state("PR")

    IO.inspect(supervise_with_validation(normal_recipe, responsible),
      label: "Supervision of Corn in PR"
    )
  end

  # ============================================================================
  # EXERCISE 4: AUDIT WITH TR HISTORY
  # ============================================================================

  @doc """
  ## 🔴 Exercise ART.4: Complete Traceability with ART

  **Problem:**
  Create a history that tracks all changes to a recipe,
  including who (which TR) made each modification and when.

  **Expected structure:**
  ```
  [
    {timestamp, responsible, action, recipe},
    {timestamp, responsible, action, recipe},
    ...
  ]
  ```
  """
  defmodule ART_History do
    @moduledoc false
    defstruct [:recipe, :timeline]

    def new(recipe) do
      %ART_History{
        recipe: recipe,
        timeline: []
      }
    end

    def register_change(history, responsible, action, new_recipe) do
      entry = {
        DateTime.utc_now(),
        responsible.name,
        action,
        new_recipe
      }

      %{
        history
        | recipe: new_recipe,
          timeline: history.timeline ++ [entry]
      }
    end

    def list_audit(history) do
      IO.puts("\n" <> String.duplicate("━", 70))
      IO.puts("TECHNICAL AUDIT - ART HISTORY")
      IO.puts(String.duplicate("━", 70))

      Enum.each(history.timeline, fn {timestamp, responsible, action, recipe} ->
        IO.puts("\n📅 #{timestamp}")
        IO.puts("  👤 Responsible: #{responsible}")
        IO.puts("  📝 Action: #{action}")
        IO.puts("  🌾 Crop: #{recipe.crop}")
        IO.puts("  ⚠️  Problem: #{recipe.problem}")
        IO.puts("  💊 Solution: #{recipe.solution}")
      end)

      IO.puts("\n" <> String.duplicate("━", 70))
    end
  end

  def exercise_art_4 do
    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXERCISE ART.4: TECHNICAL AUDIT WITH HISTORY")
    IO.puts(String.duplicate("=", 70))

    responsible1 = TechnicalResponsible.new(
      "Dr. Carlos Silva",
      "45678/CREA-PR",
      "Agronomist"
    )

    responsible2 = TechnicalResponsible.new(
      "Dr. Ana Costa",
      "23456/CREA-PR",
      "Agronomist"
    )

    initial_recipe = Issuer.new_recipe(301)

    history =
      ART_History.new(initial_recipe)
      |> ART_History.register_change(
        responsible1,
        "Recipe creation",
        initial_recipe
      )
      |> ART_History.register_change(
        responsible1,
        "Crop addition",
        Issuer.set_crop(initial_recipe, "Soybeans")
      )
      |> ART_History.register_change(
        responsible2,
        "Diagnosis updated",
        initial_recipe
        |> Issuer.set_crop("Soybeans")
        |> Issuer.diagnose_problem("Asian Rust")
      )

    ART_History.list_audit(history)
  end

  # ============================================================================
  # FUNCTION TO RUN ALL ART EXERCISES
  # ============================================================================

  @doc """
  Executes all ART/TR exercises in sequence.
  """
  def run_all do
    IO.puts("\n\n")
    IO.puts(String.duplicate("█", 70))
    IO.puts("ADVANCED EXERCISES: ART AND TECHNICAL RESPONSIBILITY")
    IO.puts(String.duplicate("█", 70))

    exercise_art_1()
    exercise_art_2()
    exercise_art_3()
    exercise_art_4()

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("END OF ART/TR EXERCISES")
    IO.puts(String.duplicate("=", 70) <> "\n")
  end
end
