defmodule DeskWeb.Layout.Toolbar do
  @moduledoc """
  Activity bar / Toolbar components
  
  Provides:
  - Activity icons
  - Navigation items
  - Tool selection
  """

  def render(assigns) do
    html =
      Phoenix.HTML.raw(~H"""
        <div class="toolbar" data-active={@active} data-on_select={@on_select}>
          <button class={["toolbar-button rounded-sm outline-none", @active ? "text-white bg-[#333333]" : "text-[#858585] hover:text-white"]}>
            {render_icon(@icon)}
          </button>
        </div>
      """)
    
    html
  end

  defp render_icon(assigns) do
    case assigns[:icon] do
      :files -> "📁"
      :search -> 🔍
      :scm -> "🌿"
      :extensions -> "🔧"
      :planning -> "📋"
      :settings -> "⚙️"
    end
  end
end