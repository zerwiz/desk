defmodule MyAppWeb.AgentTeamPulseView do
  @moduledoc """
  Agent team pulse grid showing agent roster with status, tokens, and work activity.
  Displays agents in a responsive grid similar to Pi-style dashboard.
  """

  use LiveComponent

  @status_colors %{
    idle: "text-[#858585]",
    running: "text-[#fb923c]",
    done: "text-[#4ade80]",
    error: "text-[#f87171]"
  }

  @status_icons %{
    idle: "○",
    running: "●",
    done: "✓",
    error: "✗"
  }

  @doc false
  def render(assigns) do
    ~H"""
    <div class="flex min-h-0 flex-col gap-3">
      <div class="pb-2 flex flex-wrap items-center gap-x-2 gap-y-1 font-mono text-[11px]">
        <span class="pl-0.5 font-bold text-[#fb923c]">◆ <%= Phoenix.HTML.escape(@team_name) %></span>
        <%= button(
            type: :button,
            title: "Toggle stream detail",
            class: "",
            onclick: &handle_stream_detail_toggle/2
        ) do %>
          <span class="text-[#cccccc]"><%= if @stream_detail do %>stream on<% else %>stream off<% end %></span>
        <% end %>
      </div>
      
      <%= if @session_tokens do %>
        <div class="pl-0.5 text-[10px] leading-tight text-[#6b6b6b]">
          Session <%= text_tokens(@session_tokens) %>
        </div>
      <% end %>
      
      <div class="h-px w-full shrink-0 bg-[#505050]" aria-hidden />
      
      <div class="grid items-stretch gap-1" style="grid-template-columns: repeat(<%= max(1, min(@members |> length, 3)) + 1>, minmax(0, 1fr)) %>">
        <%= for member <- @members do %>
          <div class="flex min-h-0 flex-col rounded-none <%= if member.status == :idle do %>border border-[#555555] bg-[#1e1e1e] font-mono text-[11px] leading-snug<% else %>border border-[#555555] bg-[#1e1e1e] font-mono text-[11px] leading-snug<% end %>">
            <div class="shrink-0 space-y-0 border-b border-[#3c3c3c] px-2 py-1.5">
              <div class="truncate font-bold <%= Phoenix.Styles.style(@status_colors[member.status]).do %>">
                <%= member.name %>
              </div>
              <div class="truncate text-[#858585]">
                ⎆ <%= member.model || "— " %>
              </div>
              <div class="truncate <%= Phoenix.Styles.style(@status_colors[member.status]).do %>">
                <%= @status_icons[member.status] %> <%= member.status %>
              </div>
              <div class="truncate text-[#858585]">[#####] <%= member.context_pct || 0 %>%</div>
              <div class="truncate text-[#858585]">
                <%= token_display(member) %>
              </div>
            </div>
            <div class="flex min-h-[2.75rem] flex-1 flex-col justify-start px-2 py-1.5 text-[#a3a3a3]">
              <div class="break-words"><%= member.work || "" %></div>
            </div>
          </div>
        <% end %>
      </div>
      
      <p class="font-mono text-[10px] leading-relaxed text-[#6b6b6b]">
        Session persona shows <strong class="text-[#858585]">running</strong> / <strong class="text-[#858585]">done</strong> 
        from chat streaming, <code class="text-[#858585]">chat_usage</code> (including live SSE <code class="text-[#858585]">streamPeek</code>). 
        Per-subagent tools, thinking lines, and separate Pi subprocess pulses remain on the multi-agent WebSocket plan.
      </p>
    </div>
    """
  end

  defp handle_stream_detail_toggle(assigns, event) do
    stream_detail = !assigns[@stream_detail]
    # Phoenix.LiveComponent.handle_event returns {:noreply, assigns} with updated state
    on_update(assigns, [stream_detail: stream_detail])
  end

  defp text_tokens(%{tokens_down: down, tokens_up: up}), do: "#{down} ↓ / #{up} ↑"
  defp text_tokens(_), do: "—"

  defp token_display(%{status: :idle}), do: "tok —"
  defp token_display(%{tokens_in: in, tokens_out: out, status: status}) do
    total = in + out
    if total > 0 do
      if status == :running do
        "↓#{in} ↑#{out} …"
      else
        "↓#{in} ↑#{out}"
      end
    else
      "tok …"
    end
  end
end
