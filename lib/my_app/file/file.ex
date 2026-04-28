defmodule MyApp.File do
  @moduledoc """
  File module
  Manages file open/close operations
  """

  alias MyApp.Files

  @doc "open/2 - Open a file"
  def open(path, options \\ []) do
    case path do
      nil ->
        {:error, "Cannot open nil path"}

      _ ->
        Files.open(path, options)
    end
  end

  @doc "close/1 - Close a file"
  def close(path) do
    Files.close(path)
  end

end
