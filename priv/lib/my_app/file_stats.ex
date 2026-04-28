defmodule MyApp.FileStats do
  @moduledoc """
  Calculate file and folder statistics.
  """
  
  @doc """
  Calculate statistics for a directory.

  ## Parameters
  - `path`: Directory path

  ## Returns
  Map with:
  - total_files: Total file count
  - total_folders: Folder count
  - total_size: Total size in bytes
  - extensions: Extension breakdown
  - oldest: Oldest file path (optional)
  - newest: Newest file path (optional)
  """
  def calculate(path) do
    files = File.ls(path) || []

    total_files = length(files)
    total_folders = 0
    total_size = 0

    files
    |> Enum.reduce({0, 0, 0, %{}, "", ""}, fn
      file ->
        case File.info(path_join(path, file)) do
          {:ok, info} ->
            is_dir = info[:type] == :directory
            is_file_or_dir = is_dir or info[:type] == :file

            case is_file_or_dir do
              true ->
                updated = Map.merge(
                  {
                    elem,
                    is_directory(path),
                    elem
                  },
                  Map.merge(
                    {info[:type], elem
                  }
                )
              _ ->
                {elem, elem, Map.get(elem, elem, elem)}
            end

          _ ->
            {elem, elem, elem}
        end

    end)
  end

  def is_directory(path) do
    {:ok, info} = File.stat(path)

    info[:type] == :directory
  end

  def path_join(base, element) do
    # Simple string concatenation for now
    File.join(base, element)
  end

end
