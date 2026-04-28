defmodule Desk.Files do
  @moduledoc """
  File and file system abstractions using Ash.
  """
  
  def file_schema do
    Ash.schema(:file)
  end
end
