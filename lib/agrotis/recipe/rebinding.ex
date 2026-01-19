defmodule Agrotis.Recipe.Rebinding do
  @moduledoc """
  Example of "Rebinding" (Variable Reassignment)

  Many times in Elixir we reuse the name of a variable.
  It is important to explain that this is not mutation,
  it is just changing the label (tag) to point to the new location in memory.

  The old data will be collected by the Garbage Collector if no one else uses it.

  ## For the context of recipe issuance:

  Immutability guarantees auditability.
  Since data never changes "in-place", you eliminate an entire class
  of common bugs in other languages (race conditions),
  where two threads try to alter the state of a recipe
  (e.g.: one validates the state while another changes the product) at the same time.
  """

  alias Agrotis.Recipe

  @doc """
  Demonstrates variable rebinding in Elixir.

  ## Example:

      iex> Agrotis.Recipe.Rebinding.example_rebinding()
  """
  def example_rebinding do
    recipe = %Recipe{id: 50}
    # saving the original reference
    original = recipe

    # Rebinding the 'recipe' variable
    recipe = %{recipe | crop: "Wheat"}
    recipe = %{recipe | problem: "Powdery Mildew"}
    recipe = %{recipe | solution: "Fungicide Y"}

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("EXAMPLE 4: REBINDING")
    IO.puts(String.duplicate("=", 70))

    # If I had saved a reference of the first line
    # in another variable, it would still be pointing to the original empty struct.
    IO.inspect(original, label: "Original (Preserved)")
    IO.inspect(recipe, label: "Rebound (Modified)")

    IO.puts("""
    💡 Note:
    The 'original' variable still has the empty data,
    while 'recipe' points to the new version with the transformations.
    """)
  end
end
