defmodule DeskWeb.ExplorerSidebarLive do
  @moduledoc """
  Explorer Sidebar Component
  
  Provides:
  - File navigation
  - File operations context menu
  - Search filtering
  - Git status integration
  """

  use DeskWeb, :live_view

  def index(assigns) do
    {:live_view_render, assigns}
  end
end