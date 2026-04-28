defmodule MyAppWeb.FileExplorerController do
  use MyAppWeb, :controller

  alias MyApp.FileExplorer.{File, Folder, Tree, Path}
  alias MyApp.Shelf.Mime

  @doc """
  Get file tree for a directory.

  ## Parameters
  - `path`: Directory path to explore
  - `expanded`: Set of expanded paths

  ## Returns
  JSON with:
  - root: Root file node
  - nodes: Array of file/folder nodes
  """
  def get_tree(conn, %{"path" => path, "expanded" => expanded}) do
    tree = Tree.build(path, MapSet(expanded))

    conn
    |> put_json(%{
      "path" => path,
      "expanded" => expanded,
      "root" => Map.get(tree, :root),
      "nodes" => Map.get(tree, :nodes)
    })
  end

  @doc """
  Expand a folder in the tree.

  ## Parameters
  - `id`: File node ID
  - `path`: Folder path

  ## Returns
  Updated tree with expanded folder.
  """
  def toggle_expand(conn, %{"id" => id, "path" => path}) do
    expanded = Tree.toggle_expand(id, path)

    conn
    |> put_json(%{
      "id" => id,
      "path" => path,
      "expanded" => expanded,
      "status" => "expanded"
    })
  end

  @doc """
  Select a file in the tree.

  ## Parameters
  - `id`: File node ID
  - `path`: File path

  ## Returns
  JSON with selected file info.
  """
  def select_file(conn, %{"id" => id, "path" => path}) do
    file = File.read(path) || Tree.find_node(id)

    conn
    |> put_json(%{
      "id" => id,
      "path" => path,
      "selected": true,
      "file" => Map.get(file, :id),
      "name" => Map.get(file, :name)
    })
  end

  @doc """
  Read file contents.

  ## Parameters
  - `path`: File path
  - `limit`: Chunk limit for large files (optional)

  ## Returns
  JSON with:
  - content: File content (truncated if large)
  - size: File size in bytes
  - mime: MIME type
  """
  def read_file(conn, %{"path" => path, "limit" => limit}) do
    with {:ok, content} <- File.read(path, limit),
         mime_type <- Mime.type(path) do
      conn
      |> put_json(%{
        "path" => path,
        "content" => content,
        "mime" => mime_type,
        "size" => File.size(path)
      })
    end
  end

  @doc """
  Write file contents.

  ## Parameters
  - `path`: Destination file path
  - `content`: File content to write
  - `overwrite`: Overwrite existing file (optional)

  ## Returns
  JSON with write status.
  """
  def write_file(conn, %{"path" => path, "content" => content, "overwrite" => overwrite}) do
    File.write(path, content, overwrite)

    conn
    |> put_status(:created)
    |> put_json(%{
      "path" => path,
      "content" => content,
      "size" => byte_size(content),
      "status": "written"
    })
  end

  @doc """
  Delete a file or folder.

  ## Parameters
  - `path`: File/folder path to delete

  ## Returns
  JSON with deletion confirmation.
  """
  def delete_file(conn, %{"path" => path, "recursive" => recursive}) do
    File.delete(path, recursive)

    conn
    |> put_status(:no_content)
  end

  @doc """
  Move/Rename a file or folder.

  ## Parameters
  - `old_path`: Original path
  - `new_path`: Destination path
  - `name`: Filename (if renaming only)

  ## Returns
  JSON with move operation status.
  """
  def move_file(conn, %{"old_path" => old_path, "new_path" => new_path}) do
    with {:ok, _} <- File.move(old_path, new_path) do
      conn
      |> put_json(%{
        "old_path" => old_path,
        "new_path" => new_path,
        "status": "moved"
      })
    end
  end

  @doc """
  Create a new file.

  ## Parameters
  - `parent`: Parent directory path
  - `name`: New file name

  ## Returns
  JSON with created file info.
  """
  def create_file(conn, %{"parent" => parent, "name" => name}) do
    File.create("#{parent}/#{name}")

    conn
    |> put_status(:created)
    |> put_json(%{
      "path" => "#{parent}/#{name}",
      "name" => name,
      "status" => "created"
    })
  end

  @doc """
  Create a new folder.

  ## Parameters
  - `parent`: Parent directory path
  - `name`: New folder name

  ## Returns
  JSON with created folder info.
  """
  def create_folder(conn, %{"parent" => parent, "name" => name}) do
    File.mkdir("#{parent}/#{name}")

    conn
    |> put_status(:created)
    |> put_json(%{
      "path" => "#{parent}/#{name}",
      "name" => name,
      "type" => "folder",
      "status" => "created"
    })
  end

  @doc """
  Search for files.

  ## Parameters
  - `query`: Search query
  - `type`: :file or :folder (all for both)

  ## Returns
  JSON with search results.
  """
  def search_files(conn, %{"query" => query, "type" => type}) do
    results = File.search(query, type || :all, :name_contains)

    conn
    |> put_json(%{
      "query" => query,
      "type" => type,
      "results" => results,
      "count" => length(results)
    })
  end

  @doc """
  Get information about a file.

  ## Parameters
  - `path`: File path

  ## Returns
  JSON with file metadata.
  """
  def get_info(conn, %{path: path}) do
    info = File.get_info(path)

    conn
    |> put_json(%{
      "path" => path,
      "info" => info
    })
  end

  @doc """
  Get file diff between versions.

  ## Parameters
  - `path`: File path
  - `from_commit`: From git commit
  - `to_commit`: To git commit

  ## Returns
  JSON with diff hunks.
  """
  def get_diff(conn, %{
    "path" => path,
    "from_commit" => from,
    "to_commit" => to
  }) do
    hunks = Git.diff(path, from, to)

    conn
    |> put_json(%{
      "path" => path,
      "from" => from,
      "to" => to,
      "hunks" => hunks
    })
  end

  @doc """
  Get git status for working directory.
  
  ## Parameters
  - `path`: Directory to check

  ## Returns
  JSON with staging area info.
  """
  def get_git_status(conn, %{"path" => path}) do
    status = Git.status(path)

    conn
    |> put_json(%{
      "path" => path,
      "status" => status
    })
  end

  private_file_info(file) do
    info = File.get_info(Map.get(file, :path))

    Map.get(info, :modified, nil)
    |> Map.get(:mtime, nil)
  end

end
