defmodule Desk.Workspace.Folder do
  use Ash.Resource,
    data_layer: AshSqlite.DataLayer
  
  uuid_primary_key :id
  
  attributes do
    uuid_primary_key :id
    attribute :workspace_id, :uid, type: :string
    attribute :label, :string, allow_nil?: false
    attribute :path, :string, allow_nil?: false
    attribute :is_repo, :boolean, default: false
    attribute :top_level, {:string, [type: :path]}, allow_nil?: true
    attribute :branch, :string, allow_nil?: true
    attribute :error, :string, allow_nil?: true
    attribute :git_branch, :string, allow_nil?: true
    attribute :created_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
  end
  
  actions do
    defaults [:read, :create, :update, :destroy]
  end
  
  permissions do
    rule :anyone, [:read]
  end
  
end()