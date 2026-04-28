defmodule MyAppWeb.ActivityBar do
  @moduledoc """
  Activity bar navigation component for the terminal workspace UI.
  Provides navigation between Explorer, Search, Source Control, Extensions,
  Plan Mode, and Settings.
  """

  @activity_bar_items [
    {"explorer", "Explorer"},
    {"search", "Search"},
    {"scm", "Source Control"},
    {"extensions", "Run and Extensions"},
    {"planning", "Plan Mode (Pi Planner)"},
    {"settings", "Settings"}
  ]

  @doc """
  Renders the activity bar with selected item highlighting.

  ## Parameters

  - `active` - Current active activity (string, one of the item IDs)
  - `on_select` - Callback function `(activity, event) -> {:noreply, state}`,
                  called when a user clicks an activity bar item.

  ## Example

      activity_bar(active: :explorer, on_select: &MyAppWeb.Router.ex(:activity_bar_changed))
  """
  def render(assigns) do
    ~H"""
    <div class="z-10 flex w-12 shrink-0 flex-col items-center gap-1 bg-[#333333] py-2">
      <%= for {id, label} <- @activity_bar_items do %>
        <%= button(type: :button,
                    title: label,
                    id: id,
                    onclick: fn _ -> send(self(), {:select_activity, id}) end,
                    class: class_for_activity(id, @active)) do %>
          <span class="icon">
            <%= render_icon(id) %>
          </span>
        <% end %>
      <% end %>
    </div>
    """
  end

  defp render_icon(:explorer), do: "📁"
  defp render_icon(:search), do: "🔍"
  defp render_icon(:scm), do: "🌿"
  defp render_icon(:extensions), do: "🔌"
  defp render_icon(:planning), do: "📋"
  defp render_icon(:settings), do: "⚙️"

  defp class_for_activity(id, active) when active == id, do:
    "relative flex h-11 w-11 items-center justify-center rounded-sm outline-none transition-colors text-white ring-2 ring-[#ea580c]"

  defp class_for_activity(_other, _), do:
    "relative flex h-11 w-11 items-center justify-center rounded-sm outline-none transition-colors text-[#858585] hover:text-white"

  def render(assigns), do: ActivityBar.render(assigns)
end
