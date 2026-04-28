defmodule DeskWeb.DockPanelLive do
  @moduledoc """
  Dock Panel Component
  
  Manages:
  - Tool dock
  - Panel regions
  - Drag and drop regions
  - Panel sizing
  """
  
  def render(assigns) do
    html =
      Phoenix.HTML.raw(~H"""
        <div class="dock-panel" data-dock-region={@dock_region}>
          <button class="dock-button" onclick={@phx_click_handling}>
            <icon />
          </button>
          <slot />
          <div class="dock-handle" onmousedown={@phx_handle_event}></div>
        </div>
      """)
  end
end