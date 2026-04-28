defmodule DeskWeb.EditorPanelLive do
  @moduledoc """
  Editor Panel Component
  
  Handles:
  - Code editing
  - Multi-tab support
  - Code folding
  - Syntax highlighting
  """

  use DeskWeb, :live_view

  def render(assigns) do
    html = Phoenix.HTML.raw(~H"""
      <div class="editor-panel" data-tab-id={@tab_id}>
        <div class="tab-bar">
          {render_tabs(assigns)}
          <button class="close-tab" onclick={@close_tab_click}>×</button>
        </div>
        <div class="editor-content">
          {render_code_editor(assigns)}
        </div>
      </div>
    """)
    
    html
  end
end