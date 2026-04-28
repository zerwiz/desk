defmodule DeskWeb.ChatLive do
  use DeskWeb, :live_view
  
  # Chat interface component
  # Reference: src/components/ChatPanel.tsx
  
  def mount(_params, _session, socket) do
    socket = 
      socket
      |> assign(
        messages: [],
        input: "",
        loading: false
      )
    
    {:ok, socket}
  end
  
  def render(assigns) do
    ~H"""
    <div class="chat-interface">
      <div class="chat-messages">
        {for message <- assigns.messages, do: render_message(comment(message))}
        
        if assigns.loading do
          <div class="loading-indicator">Thinking...</div>
        end
      </div>
      
      <div class="chat-input-area">
        <textarea placeholder="Type your message...">{assigns.input}</textarea>
      </div>
    </div>
    """
  end
  
  defp render_message(assigns) do
    ~H"""
    <div class="message-#{assigns.message}">
      <strong>{case assigns.message do
          "system"  -> "System"
          "user"    -> assigns.input
          "assistant" -> assigns.input
          "tool"    -> assigns.input
        end}</strong>
      <div>{assigns.input}</div>
    </div>
    """
  end
  
  def handle_event({:send_message, input}, socket) when not is_empty(input) do
    # Push to Chat Runtime
    socket = 
      socket
      |>assign(
        messages: assigns(assigns, messages: assigns.messages) ++ [{"user" => input}],
        loading: true
      )
      
    {:noreply, socket}
  end
  
  def handle_info({:chat_delta, delta}, socket) do
    # Streaming response from chat runtime
    {:noreply, socket}
  end
  
  def handle_info({:tool_call, call}, socket) do
    # Tool call received
    {:noreply, socket}
  end
end