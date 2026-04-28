defmodule MyAppWeb.FileExplorerComponent do
  @moduledoc """
  File explorer component showing a recursive file tree.
  Displays files and folders with expand/collapse functionality.
  """

  use LiveComponent

  @doc false
  def render(assigns) do
    ~H"""
    <div class="file-tree-wrapper">
      <%= for file_or_folder <- @files do %>
        <%= render_file_item(file_or_folder, @selected_path, @on_select_file) %>
      <% end %>
    </div>
    """
  end

  defp render_file_item(%{name: name, path: path, is_folder?: is_folder, children: children}, selected_path, on_select_file) when is_folder do
    selected = path == selected_path
    ~H"""
    <div class="tree-item <%= if selected do %>selected<% end %> <%= if is_folder do %>folder<% else %>file<% end %>">
      <span class="icon"><%= icon_for_name(name) %></span>
      <span class="name"><%= name %></span>
      <%= if selected do %>
        <span class="path"><%= path %></span>
      <% end %>
    </div>
    """
  end

  defp render_file_item(%{name: name, path: path, is_folder?: false}, selected_path, on_select_file) do
    ~H"""
    <div class="tree-file <%= if path == selected_path do %>selected<% end %>">
      <span class="icon">📄</span>
      <span class="name"><%= name %></span>
      <%= if path == selected_path do %>
        <span class="path"><%= path %></span>
      <% end %>
    </div>
    """
  end

  defp icon_for_name(name) do
    if path = path_for_file?(name) do
      ~c[📄] ++ [" #{name}"]
    else
      ~c[📁] ++ [" #{name}"]
    end
  end

  defp path_for_file?("mix.exs"), do: "mix.exs"
  defp path_for_file?("README.md"), do: "README.md"
  defp path_for_file?("TODO.md"), do: "TODO.md"
  defp path_for_file?(""), do: "~"
  defp path_for_file?(_), do: nil
end
