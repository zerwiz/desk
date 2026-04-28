defmodule MyApp.Files do
  @moduledoc """
  Files module
  Manages file open/close operations with File and Shelf
  """
  
  require Logger
  
  @spec open(String.t(), Keyword.t()) :: {:ok, any(), any(), any()} | {:error, any()}
  def open(path, options) do
    with {:ok, _, _, _} = MyApp.File.open(path, options) do
      MyApp.Shelf.put(path, options)
      {:ok, File.read(path) || "", options || %{}}
    end
  end
  
  @spec close(String.t()) :: :ok
  def close(path) do
    MyApp.Shelf.remove(path)
    :ok
  end
end
