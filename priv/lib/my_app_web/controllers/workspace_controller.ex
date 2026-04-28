defmodule MyAppWeb.WorkspaceController do
  use MyAppWeb, :controller

  alias MyApp.Workspace.{Workspace, Folders}

  @doc """
  Create a new workspace.

  ## Parameters
  - `name`: Workspace name
  - `path`: Root path for workspace
  - `theme`: Optional theme

  ## Returns
  JSON with workspace creation confirmation.
  """
  def create_workspace(conn, %{"name" => name, "path" => path, "theme" => theme}) do
    with {:ok, id} <- Workspace.create(name, path, theme) do
      conn
      |> put_status(:created)
      |> put_json(%{
        "id" => id,
        "name" => name,
        "path" => path,
        "theme" => theme
      })
    end
  end

  @doc """
  Switch to a workspace.

  ## Parameters
  - `workspace_id`: Workspace ID to switch to

  ## Returns
  JSON with switch confirmation.
  """
  def switch_workspace(conn, %{"workspace_id" => workspace_id}) do
    with {:ok, workspace} <- Workspace.get(workspace_id) do
      # Set as active workspace
      Workspace.set_active(workspace_id)

      conn
      |> put_status(:ok)
      |> put_json(%{
        "workspace_id" => workspace_id,
        "id" => workspace.id,
        "name" => workspace.name,
        "path" => workspace.path,
        "active": true,
        "theme" => workspace.theme
      })
    end
  end

  @doc """
  Get active workspace.

  ## Parameters
  None (optional params: workspace_id)

  ## Returns
  JSON with active workspace info.
  """
  def get_active(conn, params) do
    active = Workspace.get_active

    conn
    |> put_status(:ok)
    |> put_json(%{
      "workspace" => active,
      "active_id" => Map.get(active, :id)
    })
  end

  @doc """
  List all workspaces.

  ## Parameters
  None (optional params: active)

  ## Returns
  JSON array of workspace names.
  """
  def list_workspaces(conn, params) do
    workspaces = Workspace.list()

    conn
    |> put_status(:ok)
    |> put_json(%{
      "workspaces" => workspaces,
      "count" => length(workspaces)
    })
  end

  @doc """
  Delete a workspace.

  ## Parameters
  - `workspace_id`: Workspace ID to delete
  - `force`: Force deletion (optional)

  ## Returns
  JSON with deletion confirmation.
  """
  def delete_workspace(conn, %{"workspace_id" => workspace_id, "force" => force}) do
    with :ok <- Workspace.delete(workspace_id, force) do
      conn
      |> put_status(:no_content)
    end
  end

  @doc """
  Rename a workspace.

  ## Parameters
  - `workspace_id`: Workspace ID to rename
  - `name`: New workspace name

  ## Returns
  JSON with rename confirmation.
  """
  def rename_workspace(conn, %{"workspace_id" => workspace_id, "name" => name}) do
    with {:ok, _} <- Workspace.rename(workspace_id, name) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "workspace_id" => workspace_id,
        "name" => name,
        "status" => "renamed"
      })
    end
  end

  @doc """
  Get workspace files.

  ## Parameters
  - `workspace_id`: Workspace ID
  - `path`: Optional filter path

  ## Returns
  JSON array of file entries.
  """
  def get_workspace_files(conn, %{"workspace_id" => workspace_id, "path" => path}) do
    with {:ok, workspace} <- Workspace.get(workspace_id) do
      with {:ok, files} <- Folders.list(workspace.path, path) do
        conn
        |> put_status(:ok)
        |> put_json(%{
          "workspace_id" => workspace_id,
          "path" => path,
          "files" => files
        })
      end
    end
  end

  @doc """
  Get workspace settings.

  ## Parameters
  - `workspace_id`: Workspace ID

  ## Returns
  JSON with workspace settings.
  """
  def get_settings(conn, %{"workspace_id" => workspace_id}) do
    settings = Workspace.get_settings(workspace_id)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "workspace_id" => workspace_id,
      "settings" => settings
    })
  end

  @doc """
  Update workspace settings.

  ## Parameters
  - `workspace_id`: Workspace ID
  - `settings`: Settings to update

  ## Returns
  JSON with update confirmation.
  """
  def update_settings(conn, %{"workspace_id" => workspace_id, "settings" => settings}) do
    with {:ok, _} <- Workspace.set_settings(workspace_id, settings) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "workspace_id" => workspace_id,
        "settings" => settings,
        "status" => "updated"
      })
    end
  end

  @doc """
  Create a folder in workspace.

  ## Parameters
  - `workspace_id`: Workspace ID
  - `parent`: Parent folder path
  - `name`: Folder name

  ## Returns
  JSON with created folder info.
  """
  def create_folder(conn, %{
    "workspace_id" => workspace_id,
    "parent" => parent,
    "name" => name
  }) do
    with {:ok, workspace, _} <- Workspace.get_workspace_info(workspace_id) do
      full_name = path_join(parent, name)

      with {:ok, _} <- Folder.create(full_name) do
        conn
        |> put_status(:created)
        |> put_json(%{
          "workspace_id" => workspace_id,
          "path" => full_name,
          "name" => name,
          "status" => "created"
        })
      end
    end
  end

  @doc """
  Delete a folder in workspace.

  ## Parameters
  - `workspace_id`: Workspace ID
  - `path`: Folder path
  - `recursive`: Remove recursively (optional)

  ## Returns
  JSON with deletion confirmation.
  """
  def delete_folder(conn, %{
    "workspace_id" => workspace_id,
    "path" => path,
    "recursive" => recursive
  }) do
    with {:ok, _} <- Folders.delete(path, recursive) do
      conn
      |> put_status(:no_content)
    end
  end

  @doc """
  Get workspace stats.

  ## Parameters
  - `workspace_id`: Workspace ID

  ## Returns
  JSON with workspace statistics.
  """
  def get_stats(conn, %{"workspace_id" => workspace_id}) do
    with {:ok, workspace} <- Workspace.get(workspace_id) do
      stats = File_stats.calculate(workspace.path)

      conn
      |> put_status(:ok)
      |> put_json(%{
        "workspace_id" => workspace_id,
        "stats" => stats
      })
    end
  end

def private_path_join(parent, name) when is_binary(parent) and is_binary(name) do
  IO.puts(String.join(["#", parent, name]))
end

end
