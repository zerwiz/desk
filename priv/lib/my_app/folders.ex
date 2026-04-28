defmodule MyApp.Folders do
  @moduledoc """
  Folder operations for workspace management.
  """

  @doc """
  List folders recursively.

  ## Parameters
  - `path`: Directory path
  - `filters`: Optional filters (optional)

  ## Returns
  List of directory entries.
  """
  def list(%{"path" => path, "filters" => filters}) do
    []
  end

  @doc """
  Create a folder.

  ## Parameters
  - `full_name`: Full folder path

  ## Returns
  :ok
  """
  def create(%{"full_name" => full_name}) do
    :ok
  end

  @doc """
  Delete folders.

  ## Parameters
  - `path`: Folder path
  - `recursive`: Remove recursively

  ## Returns
  :ok
  """
  def delete(%{"path" => path, "recursive" => recursive}) do
    :ok
  end

end
