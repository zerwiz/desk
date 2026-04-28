defmodule Desk.Workspace.Folder do
  use Ash.Resource,
    data_layer: AshQuery.DataLayer
    
  uuid_primary_key :id
  
  attributes do
    uuid_primary_key :id
    attribute :abs_path, :string, allow_nil?: false
    attribute :display_name, :string, allow_nil?: false
    attribute :git_repo_root, {:string, [type: :path]}, allow_nil?: true
    attribute :git_branch, :string, allow_nil?: true
    attribute :git_status, :string, constraints: [one_of: [:clean, :modified, :untracked, :staged, :conflict]], allow_nil?: true
    attribute :is_workspace_root, :boolean, default: true
    attribute :created_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
    
    ## Ash hooks for computed fields
  end
  
  actions do
    defaults [:read, :create, :update, :destroy]
  end
  
  queries do
    query :list do
      order_by :asc_by [display_name]
    end
  end
  
  permissions do
    rule :anyone, [:read]
    rule :admin, roles: [:admin], allow: [:read, :create, :update, :destroy]
  end
  
end()