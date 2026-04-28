defmodule MyApp.StatusBar do
  @moduledoc """
  Status Bar Component
  """

  use Phoenix.Component

  def render(assigns) do
    ~H"""
    <footer class="fixed bottom-0 flex w-full border-t border-gray-700 bg-gray-800" id="status-bar">
      <div class="flex h-6 items-center justify-between w-full text-xs px-2">
        <div class="flex items-center gap-4">
          <span class="text-blue-500 hidden">
            Active session: #{get_session(:session_id) || "none"}
          </span>
        </div>
      </div>
    </footer>
    """
  end
end