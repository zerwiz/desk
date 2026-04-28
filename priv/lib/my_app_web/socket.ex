# Socket for real-time terminal and chat streaming
@topic "broadcast"

defmodule MyAppWeb.WebSocket do
  @moduledoc """
  Real-time WebSocket for streaming terminal output and chat messages
  """
  use Phoenix.Channel

  alias MyApp.Terminal.{PTY, ProcessGroup}
  alias MyApp.Chat.Message

  def connect("terminal:" <> _session_id, socket) do
    {:ok, socket}
  end

  def connect("chat:" <> _session_id, socket) do
    {:ok, socket}
  end

  def join("broadcast:terminal", _params, socket) do
    {:ok, socket}
  end

  def join("broadcast:chat", _params, socket) do
    {:ok, socket}
  end

  def handle_in("execute", %{"terminal_id" => id, "command" => cmd}, socket) do
    ProcessGroup.execute(id, cmd)
  end

  def handle_in("stream", %{"terminal_id" => id, "command" => cmd}, socket) do
    PTY.stream_output(id, cmd)
  end

  def handle_in("resize", %{"terminal_id" => id, "rows" => r, "cols" => c}, socket) do
    ProcessGroup.resize(id, r, c)
  end

  def handle_in("stdin", %{"terminal_id" => id, "stdin" => data}, socket) do
    ProcessGroup.send_input(id, data)
  end

  def handle_in("resize", %{"rows" => r, "cols" => c}, socket) do
    %{socket | assign: %{width: c, height: r}}
  end

  def handle_in("focus", _event, socket) do
    socket
  end

  def handle_in("blur", _event, socket) do
    socket
  end

  def join("broadcast:chat", _params, socket) do
    {:ok, assign(socket, messages: [])}
  end

  def handle_in({"message", _msg_type} = event, %{"content" => content}, socket) do
    {:noreply, assign(socket, messages: socket.assigns.messages ++ [event])}
  end

  def handle_in({"complete", %{"usage" => usage}}, _event, socket) do
    {:noreply, assign(socket, usage: usage)}
  end

end
