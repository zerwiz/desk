defmodule MyApp.Git do
  @moduledoc """
  Git operations for the workspace.
  """

  @command_prefix "git"

  @doc """
  Get git diff between commits.

  ## Parameters
  - `path`: File path
  - `from`: From commit SHA/hex
  - `to`: To commit SHA/hex

  ## Returns
  List of hunks.
  """
  def diff(path, from, to) do
    case System.cmd("git", git_opts(path, from, to)) do
      {:ok, output} ->
        lines = String.split(output, "\n")

        lines
        |> Enum.reject(&is_nil/1)
        |> Enum.map(fn x ->
          %{"diff" => x, "path" => path, "from" => from, "to" => to}
        end)

      _ ->
        []
    end
  end

  def git_opts(path, from, to) do
    ["diff", path, "--", "#{from}...#{to}"]
  end

  @doc """
  Get git status for a directory.

  ## Parameters
  - `path`: Directory path

  ## Returns
  Map with:
  - path: Directory path
  - untracked: List of untracked files
  - staged: List of staged files (additions/deletions)
  - modified: List of modified files
  """
  def status(path) do
    case System.cmd("git", git_opts(path)) do
      {:ok, output} ->
        untracked = " Untracked files:"
        staged = " Staged changes:"
        modified = " Modified files:"

        untracked = [] # For now
        staged = [] # For now
        modified = [] # For now

        %{
          path: path,
          untracked: untracked,
          staged: staged,
          modified: modified
        }

      _ ->
        %{
          path: path,
          untracked: [],
          staged: [],
          modified: []
        }
    end
  end

  def git_opts(path) do
    ["status", path]
  end

end
