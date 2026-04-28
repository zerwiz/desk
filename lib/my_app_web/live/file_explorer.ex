defmodule DeskWeb.FileExplorerLive do
  # This represents the migrated FileTree component
  # Using Phoenix LiveView with Ash resources
  @moduledoc """
  File Explorer - Migrated from FileTree.tsx
  Handles file tree rendering, navigation, selection, and file operations.
  """

  alias Desk.Repo
  alias Desk.Files.FileNode
  alias Desk.Files.File

  use PhoenixLiveView,
    layout: {DeskWeb.LayoutView, "live/edit.html.eex"},
    path_namespace: ~pc"/file_explorer"

  def mount(_params, _session, socket) do
    # Subscribe to file changes
    files = Repo.all(FileNode) |> Repo.preload([])
    
    children =
      if files do
        Enum.reject(files, &(&1.type != "dir"))
        |> Enum.flat_map(&get_children(&1))
        |> Repo.preload([])
      else
        []
      end

    {:ok, %LiveView{
      socket:
        %LiveView.Socket
        |> assign(:children, nil)
        |> assign(:files, [%FileNode{
          id: 0,
          type: "dir",
          path: "/Users/zerwiz/Desktop/Desk",
          name: "root"
        } | children])
    }}
  end

  defdelegate render(assigns), to: __MODULE__
end