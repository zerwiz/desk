defmodule MyApp.FileExplorer.Resource.File do
  @moduledoc """
  File resource for Ash.
  """

  use Ash.Resource,
    data_layer: AshSqlite.DataLayer

  uuid_primary_key :id

  attributes do
    field :path, :string
    field :name, :string
    field :mime, :string
    field :size, :integer
    field :parent_id, :id

    timestamps type: :utc_datetime
    uuid_primary_key :id
    attribute :path, :string
    attribute :name, :string
    attribute :mime, :string
    attribute :size, :integer
    attribute :parent_id, :id, allow_nil?: true
    attribute :created_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
    attribute :updated_at, {:utc_datetime, [type: :utc]}
  end

  actions do
    defaults [:read, :create, :update, :destroy]
  end

  permissions do
    rule :anyone, [:read, :create, :update, :destroy]
  end

end
