defmodule MyAppWeb.ActivityBar do
  @moduledoc """
  Activity Bar Component
  Renders the sidebar with activity icons
  """
  
  use Phoenix.Component
  
  @activity_bar_items [
    {"explorer", "📁", "Explorer"},
    {"search", "🔍", "Search"},
    {"scm", "🌿", "Source Control"},
    {"extensions", "🔌", "Extensions"},
    {"planning", "📋", "Planning"},
    {"settings", "⚙️", "Settings"}
  ]
  
  @doc "render/1 - Render the activity bar"
  def render(assigns) do
    ~H"""
    <aside
      id="activity-bar"
      class="relative flex w-12 shrink-0 flex-col items-center gap-1 
                     border-r border-[#252526] 
                     bg-[#333333] px-2 py-2"
      tabindex="-1"
    >
      <%= for {id, icon, label} <- @activity_bar_items do %>
        <%= link(
            to: "/#{id}",
            class: 
              "flex h-11 w-11 items-center justify-center rounded-sm 
               text-[#{if @active_action == id, do: "#ffffff", else: "#858585"}]} 
               hover:text-white hover:bg-[#454545]",
            role: "button",
            aria_label: label
          ) do %>
          <span class="text-lg"><%= icon %></span>
        <% end %>
      <% end %>
      
      <%= render_slot(@inner_blocks) %>
    </aside>
    """
  end
  
  def activity_bar_items do
    [
      {"explorer", "📁", "Explorer"},
      {"search", "🔍", "Search"},
      {"scm", "🌿", "Source Control"},
      {"extensions", "🔌", "Extensions"},
      {"planning", "📋", "Planning"},
      {"settings", "⚙️", "Settings"}
    ]
  end
  
  @doc "active_item/0 - Get the currently active activity"
  def active_item do
    case get_session(:active_activity) do
      nil -> "explorer"
      activity -> activity
    end
  end
  
end
