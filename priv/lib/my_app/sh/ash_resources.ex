defmodule Desk.Repo.AshResources do
  @moduledoc """
  Ash resources for files and file nodes.
  Migrated from React components to Ash framework.
  """
  
  import Ash
  
  alias Desk.Repo
  
  def file_node do
    schema =
      Ash.resource(:file_node)
      |> Ash.change_set(:insert, [])
      |> Ash.change_set(:update, [
        name: [type: :string],
        path: [type: :string]
      ])
      |> Ash.change_set(:delete, [])
      |> Ash.change_set(:read, [:id, :name, :path, :type, :git_status])
  
  end
end
