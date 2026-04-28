defmodule MyApp.FileStats do
  @moduledoc """
  Calculate file and folder statistics.
  """

  def calculate(path) do
    files = File.ls(path) || []
    Enum.reduce(files, %{}, fn file, acc ->
      case File.stat(Path.join(path, file)) do
        {:ok, info} ->
          type = info[:type]
          size = if type == :file, do: info[:size], else: 0
          ext = Path.extname(file)
          new_acc = Map.put(acc, String.trim_leading(ext, "."), Map.get(acc, ext, 0) + 1)
          new_acc
        _ ->
          acc
      end
    end)
  end

  def is_directory(path) do
    case File.stat(path) do
      {:ok, info} -> info[:type] == :directory
      _ -> false
    end
  end

  def path_join(base, element) do
    Path.join(base, element)
  end
end
