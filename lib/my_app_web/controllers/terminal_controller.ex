defmodule MyAppWeb.TerminalController do
  use MyAppWeb, :controller

  alias MyApp.Terminal.{Session, PTY, ProcessGroup}

  @doc """
  Create a new terminal session.
  
  ## Parameters
  - `shell`: Shell to start (bash, zsh, sh, etc.)
  - `cwd`: Working directory (optional)

  ## Returns
  JSON with:
  - terminal_id: Unique terminal identifier
  - session_id: Process group session ID
  - shell: Shell name
  """
  def create_session(conn, %{"shell" => shell, "cwd" => cwd}) do
    shell = String.to_atom(shell)
    cwd = cwd || "/home/user"

    with {:ok, session_id} <- Session.start(session, cwd) do
      conn
      |> put_status(:created)
      |> json(%{
        "terminal_id" => session_id,
        "shell" => shell,
        "cwd" => cwd,
        "timestamp" => DateTime.utc_now() |> DateTime.to_iso8601()
      })
    end
  end

  @doc """
  Execute a command in the terminal session.
  
  ## Parameters
  - `terminal_id`: Terminal session ID
  - `command`: Command string to execute
  - `stdin`: Optional stdin stream

  ## Returns
  JSON with:
  - output: Command output
  - exit_code: Command exit code
  - duration: Execution duration in ms
  """
  def execute_command(conn, %{"terminal_id" => terminal_id, "command" => command}) do
    shell = :bash
    cwd = "/home/user"

    # Execute command via PTY
    process = ProcessGroup.start(terminal_id, command, cwd)

    # Wait for completion (with timeout)
    result = Process.Group.wait(process, 10000)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "command" => command,
      "exit_code" => Map.get(result, :exit_code, 0),
      "output" => Map.get(result, :stdout, ""),
      "duration_ms" => Map.get(result, :duration, 0),
      "timestamp" => DateTime.utc_now() |> DateTime.to_iso8601()
    })
  end

  @doc """
  Stream command output to client.
  
  ## Parameters
  - `terminal_id`: Terminal session ID
  - `command`: Command to stream
  - `stream`: Stream chunk size (optional)

  ## Returns
  Continuous data stream of command output.
  """
  def stream_command(conn, %{"terminal_id" => terminal_id, "command" => command}) do
    # Stream command output
    stream_output(conn, terminal_id, command)
  end

  @doc """
  Send stdin to running command.
  
  ## Parameters
  - `terminal_id`: Terminal session ID
  - `stdin`: Input bytes to send

  ## Returns
  JSON with:
  - "status": :ok or :error
  - "bytes_sent": Bytes that were sent
  """
  def send_stdin(conn, %{
    "terminal_id" => terminal_id,
    "stdin" => stdin
  }) do
    ProcessGroup.send_input(terminal_id, stdin)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "stdin" => stdin,
      "bytes_sent" => byte_size(stdin)
    })
  end

  @doc """
  Resize terminal window.
  
  ## Parameters
  - `terminal_id`: Terminal session ID
  - `rows`: Number of rows
  - `colums`: Number of columns

  ## Returns
  JSON confirmation.
  """
  def resize_term(conn, %{"terminal_id" => terminal_id, "rows" => rows, "colums" => cols}) do
    ProcessGroup.resize(terminal_id, rows, cols)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "rows" => rows,
      "cols" => cols,
      "status" => "resized"
    })
  end

  @doc """
  Get terminal history.
  
  ## Parameters
  - `terminal_id`: Terminal session ID
  - `limit`: Number of history entries (optional)

  ## Returns
  JSON with command history.
  """
  def get_history(conn, %{
    "terminal_id" => terminal_id,
    "limit" => limit
  }) do
    history = ProcessGroup.get_history(terminal_id, limit || 100)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "history" => history,
      "count" => length(history)
    })
  end

  @doc """
  Clear terminal screen.
  
  ## Parameters
  - `terminal_id`: Terminal session ID

  ## Returns
  JSON with cleared terminal status.
  """
  def clear_screen(conn, %{terminal_id: terminal_id}) do
    ProcessGroup.clear(terminal_id)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "action" => :clear
    })
  end

  @doc """
  Scroll output by lines.
  
  ## Parameters
  - `terminal_id`: Terminal session ID
  - `direction`: :up or :down
  - `lines`: Number of lines

  ## Returns
  JSON with scroll information.
  """
  def scroll(conn, %{"terminal_id" => terminal_id, "direction" => dir, "lines" => lines}) do
    ProcessGroup.scroll(terminal_id, dir, lines)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "direction" => dir,
      "lines" => lines,
      "status" => :scrolled
    })
  end

  @doc """
  Kill/Close terminal session.
  
  ## Parameters
  - `terminal_id`: Terminal session ID

  ## Returns
  JSON termination confirmation.
  """
  def terminate(conn, %{terminal_id: terminal_id}) do
    {:ok, :terminated} = ProcessGroup.terminate(terminal_id)

    conn
    |> put_status(:no_content)
  end

  @doc """
  Get terminal session info.
  
  ## Parameters
  - `terminal_id`: Terminal session ID

  ## Returns
  JSON with session metadata.
  """
  def get_info(conn, %{terminal_id: terminal_id}) do
    info = ProcessGroup.get_info(terminal_id)

    conn
    |> put_status(:ok)
    |> json(%{
      "terminal_id" => terminal_id,
      "shell" => info.shell,
      "cwd" => info.cwd,
      "pid" => info.pid,
      "running" => info.running
    })
  end

  @doc """
  List all active terminal sessions.

  ## Returns
  JSON array of active sessions.
  """
  def list_sessions(conn, %{}) do
    sessions = ProcessGroup.list()

    conn
    |> put_status(:ok)
    |> json(%{
      "sessions" => sessions,
      "count" => length(sessions)
    })
  end

  private_stream_output(conn, terminal_id, command) do
    # Stream output logic
    PTY.stream(terminal_id, command)

    conn
    |> put_resp_content_type("text/plain", "utf-8")
    |> send_chunk(PTY.get_output(terminal_id, command))
  end

end
