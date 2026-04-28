defmodule MyAppWeb.SettingsController do
  use MyAppWeb, :controller

  alias MyApp.Settings
  alias MyApp.Shelf.Mime

  @doc """
  Get current settings.

  ## Parameters
  None

  ## Returns
  JSON with current settings.
  """
  def get_settings(conn, _params) do
    settings = Settings.get()

    conn
    |> put_status(:ok)
    |> put_json(%{
      "settings" => settings,
      "version" => Settings.version
    })
  end

  @doc """
  Update settings.

  ## Parameters
  - `settings`: Map of setting keys to values

  ## Returns
  JSON with update confirmation.
  """
  def update_settings(conn, %{settings: settings}) do
    Settings.update(settings)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "settings" => settings,
      "status" => "updated"
    })
  end

  @doc """
  Get theme settings.

  ## Parameters
  - `theme`: Theme name (optional)

  ## Returns
  JSON with theme info.
  """
  def get_theme(conn, %{"theme" => theme}) do
    with {:ok, theme_info} <- Settings.get_theme(theme) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "theme" => theme,
        "info" => theme_info
      })
    end
  end

  @doc """
  Set theme.

  ## Parameters
  - `theme`: Theme name to set

  ## Returns
  JSON with theme set confirmation.
  """
  def set_theme(conn, %{"theme" => theme}) do
    Settings.set_theme(theme)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "theme" => theme,
      "status" => "set"
    })
  end

  @doc """
  Get language settings.

  ## Parameters
  - `lang`: Optional language code

  ## Returns
  JSON with language info.
  """
  def get_language(conn, %{"lang" => lang}) do
    with {:ok, lang_info} <- Settings.get_language(lang) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "lang" => lang,
        "info" => lang_info
      })
    end
  end

  @doc """
  Set language.

  ## Parameters
  - `lang`: Language code to set

  ## Returns
  JSON with language set confirmation.
  """
  def set_language(conn, %{"lang" => lang}) do
    Settings.set_language(lang)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "lang" => lang,
      "status" => "set"
    })
  end

  @doc """
  Get file extensions settings.

  ## Parameters
  - `folder`: Optional folder path

  ## Returns
  JSON with file extension info.
  """
  def get_extensions(conn, %{"folder" => folder}) do
    with {:ok, extensions} <- Settings.get_extensions(folder) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "folder" => folder,
        "extensions" => extensions
      })
    end
  end

  @doc """
  Set file extensions.

  ## Parameters
  - `folder`: Folder path
  - `extensions`: Map of extensions to types

  ## Returns
  JSON with extension update confirmation.
  """
  def set_extensions(conn, %{
    "folder" => folder,
    "extensions" => extensions
  }) do
    Settings.set_extensions(folder, extensions)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "folder" => folder,
      "extensions" => extensions,
      "status" => "updated"
    })
  end

  @doc """
  Get sidebar settings.

  ## Parameters
  None

  ## Returns
  JSON with sidebar settings.
  """
  def get_sidebar(conn, _params) do
    settings = Settings.get_sidebar()

    conn
    |> put_status(:ok)
    |> put_json(%{
      "sidebar" => settings
    })
  end

  @doc """
  Get dock settings.

  ## Parameters
  - `dock`: Dock panel name

  ## Returns
  JSON with dock settings.
  """
  def get_dock(conn, %{"dock" => dock}) do
    with {:ok, settings} <- Settings.get_dock(dock) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "dock" => dock,
        "settings" => settings
      })
    end
  end

  @doc """
  Get keyboard bindings.

  ## Parameters
  - `key`: Optional key name

  ## Returns
  JSON with keyboard binding info.
  """
  def get_bindings(conn, %{"key" => key}) do
    with {:ok, bindings} <- Settings.get_bindings() do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "bindings" => bindings
      })
    end
  end

  @doc """
  Search for commands.

  ## Parameters
  - `query`: Search query

  ## Returns
  JSON with matching commands.
  """
  def search_commands(conn, %{"query" => query}) do
    with {:ok, commands} <- Settings.search_commands(query) do
      conn
      |> put_status(:ok)
      |> put_json(%{
        "query" => query,
        "commands" => commands
      })
    end
  end

  @doc """
  Get telemetry settings.

  ## Parameters
  - `enabled`: Enable/disable telemetry

  ## Returns
  JSON with telemetry status.
  """
  def get_telemetry(conn, _params) do
    enabled = Settings.telemetry_enabled?

    conn
    |> put_status(:ok)
    |> put_json(%{
      "telemetry" => enabled
    })
  end

  @doc """
  Set telemetry mode.

  ## Parameters
  - `enabled`: Enable/disable telemetry
  - `mode`: telemetry mode

  ## Returns
  JSON with telemetry update confirmation.
  """
  def set_telemetry(conn, %{
    "enabled" => enabled,
    "mode" => mode
  }) do
    Settings.set_telemetry(enabled, mode)

    conn
    |> put_status(:ok)
    |> put_json(%{
      "telemetry" => enabled,
      "mode" => mode,
      "status" => "updated"
    })
  end

end
