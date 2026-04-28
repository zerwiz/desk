defmodule Desk.Claw.Schedule do
  use Ash.Resource,
    data_layer: AshSqlite.DataLayer
  
  uuid_primary_key :id
  
  attributes do
    uuid_primary_key :id
    attribute :agent_name, :string, allow_nil?: false
    attribute :name, :string, allow_nil?: false
    attribute :description, :string, allow_nil?: true
    attribute :cron, :string, default: "*/5 * * * *"
    attribute :trigger_mode, :atom, constraints: [one_of: [:cron, :once]], default: :cron
    attribute :run_once_at, {:utc_datetime, [type: :utc]}, allow_nil?: true
    attribute :enabled, :boolean, default: true
    attribute :status, :atom, constraints: [one_of: [:enabled, :disabled, :executing, :error]], default: :enabled
    attribute :last_run, {:utc_datetime, [type: :utc]}, allow_nil?: true
    attribute :last_result, :atom, constraints: [one_of: [:success, :error, :pending]], allow_nil?: true
    attribute :execution_count, :integer, default: 0
    attribute :created_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
    attribute :updated_at, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
  end
  
  actions do
    defaults [:read, :create, :update, :destroy]
  end
  
  permissions do
    rule :anyone, [:read, :create, :update, :destroy]
    rule :enabled_read, enabled: true, allow: [:read]
  end
  
end()