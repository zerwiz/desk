defmodule MyAppWeb.StatusBar do
  @moduledoc """
  Status Bar Component
  """
  
  use Phoenix.Component
  
  def render(assigns) do
    ~H"""
    <footer class="fixed bottom-0 flex w-full border-t border-[#252526] bg-[#333333]" id="status-bar">
      <div class="flex h-6 items-center justify-between w-full text-xs px-2">
        <div class="flex items-center gap-4">
          <span class="text-[#858585]">
            <%= if @last_run do %>
              <span class="text-[#fb923c]">Running: #{get_session(:last_run)}</span>
            <% else %>
              <span class="text-[#858585]">Idle</span>
            <% end %>
          </span>
        </div>
        
        <div class="flex items-center gap-4">
          <span class="text-[#858585]">
            <span class="text-[#858585]">Ln 1, Col 1</span>
          </span>
          <span class="text-[#858585]">
            UTF-8
          </span>
        </div>
      </div>
      
      <%= render_slot(@inner_blocks) %>
    </footer>
    """
  end
  
end
