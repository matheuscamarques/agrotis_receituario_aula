defmodule Agrotis.Recipe.TechnicalResponsible do
  @moduledoc """
  Technical Responsibility Module for Agronomic Recipes.

  This module implements patterns of **TR (Technical Responsible)** and **ART (Technical Risk Assessment)**,
  fundamental in Brazilian agricultural legislation for traceability and regulatory compliance.

  ## Normative Context

  In Brazil, Federal Law nº 6.894/1980 (on pesticides) and MAPA (Ministry of Agriculture and Cattle Raising)
  require that all technical recommendations for pesticides be supervised by an Agronomist or
  Forest Engineer registered with CREA (Regional Council of Engineering and Agronomy).

  The **ART (Technical Responsibility Note)** documents the technical responsible for the operation.

  ## Practical Example: Pattern Matching with Responsibility

  ```elixir
  responsible = TechnicalResponsible.new("Dr. Silva", "12345/CREA-PR", "Agronomist")
  supervised_recipe = TechnicalResponsible.supervise(recipe, responsible)

  case TechnicalResponsible.validate_art(supervised_recipe) do
    {:ok, result} -> "Valid ART: " <> result
    {:error, result} -> "Invalid ART: " <> result
  end
  ```
  """



  # ============================================================================
  # STRUCTURE: TECHNICAL RESPONSIBLE
  # ============================================================================

  @doc """
  Struct that defines a Technical Responsible.

  Fields:
    - `:name` - Full name of the professional
    - `:crea_number` - Registration number with CREA (e.g., "12345/CREA-PR")
    - `:profession` - Profession (e.g., "Agronomist")
    - `:email` - Email for contact
    - `:signature_date` - Date of ART signature
  """
  defstruct [:name, :crea_number, :profession, :email, :signature_date]

  @doc """
  Creates a new Technical Responsible.

  ## Example

      iex> TechnicalResponsible.new("Dr. Carlos Silva", "45678/CREA-PR", "Agronomist", "carlos@agrotis.com")
      %TechnicalResponsible{name: "Dr. Carlos Silva", ...}
  """
  def new(name, crea_number, profession, email \\ nil) do
    %Agrotis.Recipe.TechnicalResponsible{
      name: name,
      crea_number: crea_number,
      profession: profession,
      email: email,
      signature_date: Date.utc_today()
    }
  end

  # ============================================================================
  # PATTERN 1: RECIPE SUPERVISION (TR)
  # ============================================================================

  @doc """
  Supervises a recipe, associating a Technical Responsible.

  Returns a tuple {recipe, responsible}.
  """
  def supervise(recipe, responsible) do
    {%{recipe | validated: true}, responsible}
  end

  # ============================================================================
  # PATTERN 2: ART VALIDATION (TECHNICAL RESPONSIBILITY NOTE)
  # ============================================================================

  @doc """
  Validates if the ART (Technical Responsibility Note) is compliant.

  Validation Rules:
  1. Responsible must be an Agronomist or Forest Engineer
  2. CREA number must be in the correct format (XXXXX/CREA-UF)
  3. Signature date cannot be in the future
  """
  def validate_art(recipe, tr) when is_map(tr) do
    with {:ok, _msg} <- validate_profession(tr.profession),
         {:ok, _msg} <- validate_crea_number(tr.crea_number),
         {:ok, _msg} <- validate_signature_date(tr.signature_date),
         {:ok, _msg} <- validate_crop_responsible(recipe, tr) do
      {:ok, "Valid ART for #{recipe.crop} supervised by #{tr.name}"}
    end
  end

  def validate_art(_recipe, _tr) do
    {:error, "Invalid Technical Responsible"}
  end

  # ============================================================================
  # PATTERN 3: TECHNICAL RISK ASSESSMENT (ART - Risk Assessment)
  # ============================================================================

  @doc """
  Evaluates technical risks of a recipe according to agricultural norms.

  Risks considered:
  - Product toxicity (Class I, II, III, IV)
  - Application timing (climate window)
  - Prohibited products by region
  - Use restrictions in specific crops
  """
  def evaluate_risks(recipe, responsible) do
    risks = [
      evaluate_prohibited_product(recipe),
      evaluate_restricted_crop(recipe),
      evaluate_restricted_state(recipe),
      evaluate_safety_interval(recipe)
    ]
    |> Enum.filter(&is_tuple/1)
    |> Enum.filter(&(elem(&1, 0) == :risk))

    case risks do
      [] ->
        {:ok, "No technical risks identified. Responsible: #{responsible.name}"}

      _ ->
        formatted_risks = Enum.map(risks, &elem(&1, 1))
        {:warning, "Risks identified: #{Enum.join(formatted_risks, "; ")}"}
    end
  end

  # ============================================================================
  # PRIVATE FUNCTIONS: VALIDATIONS
  # ============================================================================

  defp validate_profession("Agronomist"), do: {:ok, "Valid profession"}
  defp validate_profession("Forest Engineer"), do: {:ok, "Valid profession"}
  defp validate_profession("Agronomist/Forest Engineer"), do: {:ok, "Valid profession"}

  defp validate_profession(profession) do
    {:error, "Profession '#{profession}' not authorized to issue ART"}
  end

  defp validate_crea_number(crea_number) do
    if String.match?(crea_number, ~r/^\d{4,6}\/CREA-[A-Z]{2}$/) do
      {:ok, "Valid CREA number"}
    else
      {:error, "Invalid CREA format: #{crea_number}"}
    end
  end

  defp validate_signature_date(signature_date) do
    today = Date.utc_today()

    if Date.compare(signature_date, today) in [:lt, :eq] do
      {:ok, "Valid signature date"}
    else
      {:error, "Signature date cannot be in the future"}
    end
  end

  defp validate_crop_responsible(%{crop: crop}, %{profession: profession}) do
    # Forest Engineers can only supervise forest crops
    case {crop, profession} do
      {_, "Agronomist"} ->
        {:ok, "Agronomist can supervise any crop"}

      {"Eucalyptus", "Forest Engineer"} ->
        {:ok, "Forest Engineer can supervise Eucalyptus"}

      {"Pine", "Forest Engineer"} ->
        {:ok, "Forest Engineer can supervise Pine"}

      {_, "Forest Engineer"} ->
        {:error, "Forest Engineer can only supervise forest crops"}

      _ ->
        {:ok, "Profession and crop combination allowed"}
    end
  end

  # ============================================================================
  # RISK EVALUATION
  # ============================================================================

  defp evaluate_prohibited_product(%{solution: "Paraquat_X", state: state}) do
    if state in ["RS", "SC", "PR"] do
      {:risk, "Paraquat_X prohibited in #{state} since 2020"}
    else
      :ok
    end
  end

  defp evaluate_prohibited_product(_recipe), do: :ok

  defp evaluate_restricted_crop(%{crop: "Soybeans", problem: "Asian Rust", state: "RS"}) do
    {:risk, "Soybeans + Asian Rust in RS requires special supervision"}
  end

  defp evaluate_restricted_crop(_recipe), do: :ok

  defp evaluate_restricted_state(%{state: state}) do
    if state not in ["PR", "MT", "RS", "SP", "MG", "GO", "MS"] do
      {:risk, "State #{state} does not have validated technical assistance"}
    else
      :ok
    end
  end

  defp evaluate_safety_interval(%{solution: solution}) when is_binary(solution) do
    # Simulation: some products require a 21-day interval
    if String.contains?(solution, ["Beta", "Insecticide"]) do
      :ok
    else
      {:risk, "Check specific safety interval"}
    end
  end

  defp evaluate_safety_interval(_recipe), do: :ok

  # ============================================================================
  # CONSOLIDATED REPORT
  # ============================================================================

  @doc """
  Generates a complete ART report with validations and risks.
  """
  def art_report(recipe, responsible) do
    IO.puts("\n" <> String.duplicate("━", 70))
    IO.puts("ART REPORT - TECHNICAL RESPONSIBILITY NOTE")
    IO.puts(String.duplicate("━", 70))

    IO.puts("\n📋 IDENTIFICATION:")
    IO.puts("  Recipe ID: #{recipe.id}")
    IO.puts("  Crop: #{recipe.crop}")
    IO.puts("  Problem: #{recipe.problem}")
    IO.puts("  Solution: #{recipe.solution}")
    IO.puts("  State: #{recipe.state}")

    IO.puts("\n👤 TECHNICAL RESPONSIBLE:")
    IO.puts("  Name: #{responsible.name}")
    IO.puts("  Profession: #{responsible.profession}")
    IO.puts("  CREA: #{responsible.crea_number}")
    IO.puts("  Email: #{responsible.email || "Not informed"}")
    IO.puts("  Signature Date: #{responsible.signature_date}")

    IO.puts("\n✅ VALIDATIONS:")

    case validate_art(recipe, responsible) do
      {:ok, msg} ->
        IO.puts("  ✅ #{msg}")

      {:error, msg} ->
        IO.puts("  ❌ #{msg}")
    end

    IO.puts("\n⚠️  RISK EVALUATION:")

    case evaluate_risks(recipe, responsible) do
      {:ok, msg} ->
        IO.puts("  ✅ #{msg}")

      {:warning, msg} ->
        IO.puts("  ⚠️  #{msg}")
    end

    IO.puts("\n" <> String.duplicate("━", 70))
    IO.puts("END OF REPORT")
    IO.puts(String.duplicate("━", 70) <> "\n")
  end
end
