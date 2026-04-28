defmodule MyAppWeb.FileExplorerLive do
  @moduledoc """
  File Explorer LiveView
  Renders the sidebar file tree
  """
  
  use MyAppWeb, :live_view
  
  alias MyApp.{Explorer, FileSystem}
  
  @impl true
  def mount(_params, _session, socket) do
    Explorer.subscribe_to_explorer()
    Explorer.update_explorer()
    
    {:ok, assign(socket, [
      nodes: Explorer.get_explorer_state(),
      loading: false,
      error: nil,
      root_label: "Projects"
    ])}
  end
  
  @impl true
  def handle_event("select_file", %{"path" => path}, socket) do
    Explorer.open_in_editor(path)
    {:noreply, socket}
  end
  
  def handle_event("select_directory", %{"path" => path}, socket) do
    Explorer.open_in_editor(path, %{is_directory: true})
    {:noreply, socket}
  end
  
  def handle_event("rename_explorer_node", msg, socket) do
    result = Explorer.rename_explorer_node(msg["path"], msg["kind"], msg["new_name"])
    Explorer.update_explorer()
    {:noreply, socket}
  end
  
  def handle_event("delete_explorer_node", msg, socket) do
    Explorer.delete_explorer_node(msg["path"], msg["kind"])
    Explorer.update_explorer()
    {:noreply, socket}
  end
  
  def handle_event("copy_explorer_path", msg, socket) do
    Explorer.copy_explorer_path(msg["path"])
    {:noreply, socket}
  end
  
  def handle_event("move_file_to_directory", msg, socket) do
    Explorer.move_file_to_directory(msg["from_path"], msg["to_path"])
    Explorer.update_explorer()
    {:noreply, socket}
  end
  
  @impl true
  def handle_info({:update, %{:loading => loading} = info}, socket) do
    {:noreply, assign(socket, [
      loading: loading,
      nodes: info,
      root_label: "Projects"
    ])}
  end
  
  def handle_info({:error, info}, socket) do
    {:noreply, assign(socket, [
      error: info
    ])}
  end
  
  @impl true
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
          <%= if assign(@socket, :outline) do %>
            Outline
          <% else %>
            Timeline
          <% end %>
        </span>
      </div>
      
      <div class="mb-4 relative flex w-full grow flex-col gap-1 overflow-auto rounded-md border border-[#454545]">
        <%= for node <- @nodes do %>
          <div class="flex w-full rounded-md border border-transparent px-2 py-0.5 hover:border-[#454545]">
            <span class="w-full text-sm text-gray-300 <%= if node == @selected do %>font-medium text-white<% end %>">
              <%= node %>
            </span>
          </div>
        <% end %>
      </div>
      
      <%= render_slot(@inner_blocks) %>
    </aside>
    """
  end
  
end
