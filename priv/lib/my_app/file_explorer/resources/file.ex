defmodule MyApp.FileExplorer.Resource.File do
  @moduledoc """
  File resource for Phoenix API.
  """

  alias MyApp.FileExplorer

  schema FileExplorer, table: :files do
    field :path, :string
    field :name, :string
    field :mime, :string
    field :size, :integer
    field :parent_id, :id

    timestamps type: :utc_datetime
  end

  def upsert(%{path: path, name: name, mime: mime, size: size, parent_id: parent_id} = attrs) do
    FileExplorer.upsert(%{
      "path" => path,
      "name" => name,
      "mime" => mime,
      "size" => size,
      "parent_id" => parent_id
    })
  end

  def get(%{parent_id: parent_id, name: name}), do: FileExplorer.get(%{parent_id: parent_id, name: name})

  def list(%{parent_id: parent_id}), do: []

  def delete(%{id: id}), do: FileExplorer.delete(:id, id)

end
