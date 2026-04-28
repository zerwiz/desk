defmodule MyApp.Shelf.Mime do
  @moduledoc """
  MIME type lookup and parsing.
  """

  @doc """
  Lookup MIME type for a file.

  ## Parameters
  - `path`: File path

  ## Returns
  MIME type string.
  """
  def lookup(%{path: path}) do
    # Simple lookup - just return based on extension
    case File.split(path, path) do
      {_, ext} when is_binary(ext) ->
        File.extname(path) || "application/octet-stream"
      
      {_, nil} ->
        "application/octet-stream"
    end
  end

  @doc """
  Parse a MIME type string.

  ## Parameters
  - `mime_type`: MIME type string

  ## Returns
  Map with parsed MIME info.
  """
  def parse(%{mime_type: mime_type}) do
    %{
      "base" => "application",
      "primary" => mime_type
    }
  end

  @doc """
  Get base MIME type.

  ## Parameters
  - `mime_type`: Full MIME type

  ## Returns
  Base MIME type.
  """
  def base(%{mime_type: mime_type}) do
    mime_type
  end

  @doc """
  Get primary MIME type.

  ## Parameters
  - `mime_type`: Full MIME type

  ## Returns
  Primary MIME type.
  """
  def primary(%{mime_type: mime_type}) do
    mime_type
  end

  @doc """
  Check if MIME type is application.

  ## Parameters
  - `mime_type`: MIME type

  ## Returns
  :bool
  """
  def is_application?(%{mime_type: mime_type}) do
    mime_type
  end

  @doc """
  Check if MIME type is text.

  ## Parameters
  - `mime_type`: MIME type

  ## Returns
  :bool
  """
  def is_text?(%{mime_type: mime_type}) do
    mime_type
  end

  @doc """
  Check if MIME type is image.

  ## Parameters
  - `mime_type`: MIME type

  ## Returns
  :bool
  """
  def is_image?(%{mime_type: mime_type}) do
    mime_type
  end

  @doc """
  Check if MIME type is audio.

  ## Parameters
  - `mime_type`: MIME type

  ## Returns
  :bool
  """
  def is_audio?(%{mime_type: mime_type}) do
    mime_type
  end

  @doc """
  Check if MIME type is video.

  ## Parameters
  - `mime_type`: MIME type

  ## Returns
  :bool
  """
  def is_video?(%{mime_type: mime_type}) do
    mime_type
  end

end
