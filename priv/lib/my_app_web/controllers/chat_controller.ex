defmodule MyAppWeb.ChatController do
  use MyAppWeb, :controller

  alias MyApp.Chat.{Message, Orchestrator, Tools}
  alias MyApp.Sessions.{Usage, Context}

  @doc """
  Initialize chat session and start streaming response.
  
  ## Query Parameters
  - `session_id`: Unique chat session identifier
  - `messages`: Array of message objects {role, content}
  - `stream`: boolean (default: true)

  ## Response
  JSON object with stream_token or full response data.
  """
  def start_session(conn, %{"session_id" => session_id, "messages" => messages}) do
    # Initialize session usage tracking
    usage = Usage.init(session_id)

    # Start orchestrator with messages
    stream_token = Orchestrator.start_session(session_id, messages)

    conn
    |> put_status(:ok)
    |> json(%{
      "stream_token" => stream_token,
      "session_id" => session_id,
      "messages_count" => length(messages),
      "timestamp" => DateTime.utc_now() |> DateTime.to_iso8601()
    })
  end

  @doc """
  Stream chat response in chunks.

  Each chunk contains:
  - token_id: Unique chunk identifier
  - content: Text chunk content
  - type: :text, :tool_call, :error, or :complete
  """
  def stream_response(conn, %{
    "stream_token" => token,
    "session_id" => session_id,
    "messages" => messages
  }) do
    # Setup streaming context
    chunk_sequence = 0
    full_content = ""

    # Stream response chunks
    stream_response(conn, %{}, messages, chunk_sequence, full_content, token, session_id)
  end

  @doc """
  Stream a chat response with continuous chunks.
  """
  p def stream_response(conn, assign_map, messages, chunk_sequence, full_content, token, session_id) do
    # Get current message context
    current_msg_role = List.last(messages) |> Map.get(:role)

    # Stream chunk to client
    conn
    |> put_resp_content_type("text/event-stream", "utf-8")
    |> send_chunk(%{
      "token_id" => chunk_sequence,
      "session_id" => session_id,
      "content" => full_content,
      "role" => current_msg_role
    })

    # Increment and recurse for next chunk
    send_chunk(conn, messages, chunk_sequence + 1, full_content, token, session_id)
  end

  @doc """
  Complete streaming response and finalize session.
  """
  def complete_chat(conn, %{
    "stream_token" => token,
    "session_id" => session_id,
    "messages" => messages
  }) do
    # Record completion in usage tracking
    Usage.record_usage(session_id: session_id)

    conn
    |> put_status(:ok)
    |> json(%{
      "stream_token" => token,
      "session_id" => session_id,
      "complete": true,
      "final_content" => full_content(token),
      "messages" => messages,
      "usage" => Usage.get_usage(session_id)
    })
  end

  @doc """
  Add tool call to ongoing response.
  """

  def handle_tool_call(conn, map) do
    conn
    |> put_status(:ok)
    |> json(map)
  end

  @doc """
  Error handler for streaming responses.
  """
  def handle_error(conn, %{error: error, session_id: session_id}) do
    conn
    |> put_status(:bad_request)
    |> json(%{
      "error" => error,
      "session_id" => session_id,
      "code" => "stream_error"
    })
  end

  @doc """
  Cancel streaming response.
  """
  def cancel_stream(conn, %{"stream_token" => token}) do
    # Cancel ongoing stream
    Orchestrator.cancel_stream(token)

    conn
    |> put_status(:accepted)
    |> json(%{
      "status" => "cancelled",
      "stream_token" => token
    })
  end

  @doc """
  Get chat session history.
  """
  def get_session(conn, %{"session_id" => session_id}) do
    messages = Usage.get_messages(session_id)
    usage = Usage.get_usage(session_id)

    conn
    |> put_status(:ok)
    |> json(%{
      "session_id" => session_id,
      "messages_count" => length(messages),
      "messages" => messages,
      "token_usage" => Map.get(usage, :total_tokens, 0),
      "context_used" => Map.get(usage, :context_used, 0)
    })
  end

  @doc """
  Create new chat session.
  """
  def create_session(conn, %{}) do
    session_id = :crypto.strong_rand_bytes(16) |> Base.decode16()

    conn
    |> put_status(:created)
    |> json(%{
      "session_id" => session_id,
      "timestamp" => DateTime.utc_now() |> DateTime.to_iso8601()
    })
  end

  @doc """
  Delete chat session.
  """
  def delete_session(conn, %{session_id: session_id}) do
    Usage.delete_session(session_id)

    conn
    |> put_status(:no_content)
  end

  @doc """
  Get all chat sessions for user.
  """
  def list_sessions(conn, %{"user_id" => user_id}) do
    sessions = Usage.list_sessions(user_id)

    conn
    |> put_status(:ok)
    |> json(%{
      "sessions" => sessions,
      "count" => length(sessions)
    })
  end

  private_send_chunk(conn, messages, chunk_sequence, full_content, token, session_id) do
    chunk_sequence
  end

  private_full_content(token) do
    # Load full content from storage
    content = get_full_content(token) || ""
  end

end
