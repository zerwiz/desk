defmodule MyAppWeb.AgentRosterController do
  use MyAppWeb, :controller

  alias MyApp.Agent.{Roster, Member}

  @doc """
  Get current agent roster.

  ## Parameters
  - `session_id`: Session ID for roster

  ## Returns
  JSON with roster info.
  """
  def get_roster(conn, %{session_id: session_id}) do
    roster = Roster.get(session_id)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "session_id" => session_id,
      "roster" => roster,
      "size" => length(roster)
    })
  end

  @doc """
  Add new agent to roster.

  ## Parameters
  - `session_id`: Session ID
  - `type`: Agent type (agent, assistant, human)
  - `id`: Agent ID
  - `name`: Agent name
  - `avatar`: Optional avatar URL

  ## Returns
  JSON with roster update confirmation.
  """
  def add_agent(conn, %{
    "session_id" => session_id,
    "type" => type,
    "id" => id,
    "name" => name,
    "avatar" => avatar
  }) do
    with :ok <- Roster.add(session_id, type, name) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "session_id" => session_id,
        "type" => type,
        "id" => id,
        "name" => name,
        "status" => "added"
      })
    end
  end

  @doc """
  Remove agent from roster.

  ## Parameters
  - `session_id`: Session ID
  - `type`: Agent type
  - `id`: Agent ID

  ## Returns
  JSON with roster update confirmation.
  """
  def remove_agent(conn, %{
    "session_id" => session_id,
    "type" => type,
    "id" => id
  }) do
    with :ok <- Roster.remove(session_id, type, id) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "session_id" => session_id,
        "type" => type,
        "id" => id,
        "status" => "removed"
      })
    end
  end

  @doc """
  Update agent settings.

  ## Parameters
  - `session_id`: Session ID
  - `type`: Agent type
  - `id`: Agent ID
  - `settings`: Settings to update

  ## Returns
  JSON with roster update confirmation.
  """
  def update_agent(conn, %{
    "session_id" => session_id,
    "type" => type,
    "id" => id,
    "settings" => settings
  }) do
    with :ok <- Roster.update_settings(session_id, type, id, settings) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "session_id" => session_id,
        "type" => type,
        "id" => id,
        "settings" => settings,
        "status" => "updated"
      })
    end
  end

  @doc """
  Get member details.

  ## Parameters
  - `session_id`: Session ID
  - `type`: Agent type
  - `id`: Agent ID

  ## Returns
  JSON with member details.
  """
  def get_member(conn, %{
    "session_id" => session_id,
    "type" => type,
    "id" => id
  }) do
    member = Member.get(session_id, type, id)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "session_id" => session_id,
      "type" => type,
      "id" => id,
      "member" => member
    })
  end

  @doc """
  Generate agent prompt for roster.

  ## Parameters
  - `session_id`: Session ID

  ## Returns
  JSON with agent prompt.
  """
  def generate_prompt(conn, %{session_id: session_id}) do
    with {:ok, prompt} <- Roster.generate_prompt(session_id) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "session_id" => session_id,
        "prompt" => prompt
      })
    end
  end

  @doc """
  Get AI agent count for session.

  ## Parameters
  - `session_id`: Session ID

  ## Returns
  JSON with AI agent count.
  """
  def get_ai_count(conn, %{session_id: session_id}) do
    ai_count = Roster.ai_count(session_id)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "session_id" => session_id,
      "ai_count" => ai_count
    })
  end

  @doc """
  Search roster members.

  ## Parameters
  - `session_id`: Session ID
  - `query`: Search query

  ## Returns
  JSON with matching members.
  """
  def search_members(conn, %{
    "session_id" => session_id,
    "query" => query
  }) do
    members = Roster.search_members(session_id, query)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "session_id" => session_id,
      "query" => query,
      "members" => members
    })
  end

end
