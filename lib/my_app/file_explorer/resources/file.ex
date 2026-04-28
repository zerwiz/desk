defmodule Desk.FileExplorer.File do
  use Ash.Resource,
    data_layer: AshSqlite.DataLayer
  
  uuid_primary_key :id
  
  attributes do
    uuid_primary_key :id
    attribute :name, :string, allow_nil?: false
    attribute :type, :atom, constraints: [one_of: [:file, :folder]], default: :file
    attribute :path, :string, allow_nil?: false
    attribute :depth, :integer, default: 0
    attribute :is_expanded, :boolean, default: false
    attribute :is_selected, :boolean, default: false
    attribute :modified_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
    attribute :created_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
    attribute :size, :integer, default: 0
    attribute :mime_type, :string, allow_nil?: true
  end
  
  actions do
    defaults [:read, :create, :update, :destroy]
    update :toggle_expand do
      change set_attribute(:is_expanded, expr(not is_expanded))
    end
    update :select do
      change set_attribute(:is_selected, expr(true))
    end
  end
  
  permissions do
    rule :anyone, [:read]
  end
  
end()