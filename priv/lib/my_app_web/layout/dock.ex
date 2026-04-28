defmodule DeskWeb.Layout.Dock do
  @moduledoc """
  Dock panel components
  """

  def render(assigns) do
    html =
      Phoenix.HTML.raw(~H"""
        <div class="dock dock-#{@dock_region}" data-dock-region={@dock_region} data-dock-size={@dock_size}">
          <div class="dock-header" data-dock-region={@dock_region} data-dock-title-text={@dock_title_text}>
            {icon(@icon)}
            <div class="dock-title-text truncate">#{render_dock_title(assigns)}</div>
            <div class="dock-controls">
              {:safe, render_dock_controls(assigns)}
            </div>
          </div>
          <div class="dock-content">
            {render_dock_content(@assigns)}
          </div>
        </div>
      """)
    
    html
  end
end