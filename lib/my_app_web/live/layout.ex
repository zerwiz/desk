defmodule DeskWeb.LayoutView do
  @moduledoc """
  Layout components for the UI
  """
  
  alias DeskWeb.Layout
  
  def render(assigns) do
    ~H"""
    <div class="layout" data-layout-mode={@layout_mode}>
      {render_docks(assigns)}
      {render_sidebar(assigns)}
      {render_main_area(assigns)}
      {render_status_bar(assigns)}
    </div>
    """
  end

  defp render_docks(assigns) do
    if assigns[:docks] do
      ~H"""
      <div class="docks" data-dock-region={:left}>
        {render_explorer_sidebar(@assigns)}
        {render_tool_docks(assigns)}
      </div>
      <div class="docks" data-dock-region={:right}>
        {render_right_docks(@assigns)}
      </div>
      """
    end
  end
end