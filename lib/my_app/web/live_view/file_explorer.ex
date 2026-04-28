defmodule MyAppWeb.FileExplorer do
  @moduledoc """
  File Explorer LiveView Component
  Renders the file tree sidebar
  """
  
  use MyAppWeb, :live_view
  
  @required_params ~w(nodes loading error root_label selected_path open_in_main_editor_paths outline_open timeline_open workspace_tree_open explorer_search_query paths_to_expand expand_revision allow_drop_to_workspace_root)a
  
  alias MyApp.{Explorer, WorkspaceIndex}
  
  @doc "init/1 - Initialize the file explorer"
  def init(%{id: id}) do
    Explorer.subscribe_to_explorer()
    
    {:ok, assign_explorer(id, Explorer.get_explorer_state())}
  end
  
  @doc "handle_event/2 - Handle user events"
  def handle_event("select_file", %{"path" => path}, socket) do
    Explorer.open_in_editor(path)
    {:noreply, socket}
  end
  
  def handle_event("select_directory", %{"path" => path}, socket) do
    Explorer.open_in_editor(path, %{is_directory: true})
    {:noreply, socket}
  end
  
  def handle_event("rename_explorer_node", %{"path" => path, "kind" => kind, "new_name" => name}, socket) do
    Explorer.rename_explorer_node(path, kind, name)
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_event("delete_explorer_node", %{"path" => path, "kind" => kind}, socket) do
    Explorer.delete_explorer_node(path, kind)
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_event("copy_explorer_path", msg, socket) do
    Explorer.copy_explorer_path(msg["path"])
    {:noreply, socket}
  end
  
  def handle_event("new_file", msg, socket) do
    Explorer.new_file()
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_event("new_folder", msg, socket) do
    Explorer.new_folder()
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_event("move_file_to_directory", %{"from_path" => from, "to_path" => to}, socket) do
    Explorer.move_file_to_directory(from, to)
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_event("close_primary_sidebar", _, socket) do
    Explorer.toggle_explorer_visibility(false)
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  @doc "handle_params/2 - Handle WebSocket params"
  def handle_params(
    "explorer_nodes",
    params,
    socket
  ) do
    Explorer.set_explorer_nodes(params["nodes"])
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_params(
    "explorer_selected_node",
    params,
    socket
  ) do
    Explorer.set_selected_node(params["selected_node_id"])
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_params(
    "explorer_paths_opened_in_main_editor",
    params,
    socket
  ) do
    Explorer.set_opened_files(params["paths"])
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_params("explorer_paths_collapsed", params, socket) do
    Explorer.set_collapsed_paths(params)
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_params("explorer_paths_expanded", params, socket) do
    Explorer.set_expanded_paths(params)
    Explorer.get_explorer_state()
    {:noreply, assign_explorer(socket.assigns.id, Explorer.get_explorer_state())}
  end
  
  def handle_params("explorer_git_status", params, socket) do
    Explorer.set_git_status(params)
    {:noreply, socket}
  end
  
  def handle_params("explorer_git_status_text", params, socket) do
    Explorer.set_git_status_text(params)
    {:noreply, socket}
  end
  
  @doc "render/1 - Render the file explorer component"
  def render(assigns) do
    ~H"""
    <aside
      id="file-explorer"
      class="relative z-20 flex max-h-full w-64 max-w-full flex-col gap-2 overflow-hidden border-r border-[#252526] bg-[#252526] p-4"
      tabindex="-1"
    >
      <div class="flex items-center justify-between">
        <span class="text-sm font-semibold text-white">Explorer</span>
        <span class="text-xs text-gray-500">
          <%= @outline_open if @outline_open, do: "Outline", else: "Timeline" %>
        </span>
      </div>
      
      <%= render_slot(@inner_blocks) %>
    </aside>
    """
  end
  
end
