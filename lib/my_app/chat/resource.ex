defmodule Desk.Chat.Message do
  use Ash.Resource,
    data_layer: AshSqlite.DataLayer
  
  uuid_primary_key :id
  
  attributes do
    uuid_primary_key :id
    attribute :chat_id, :uid
    attribute :role, :atom, constraints: [one_of: [:system, :user, :assistant, :tool]], default: :assistant
    attribute :content, :text, allow_nil?: false
    attribute :tool_calls, :list, default: []
    attribute :tool_call_id, :string, allow_nil?: true
    attribute :name, :string, allow_nil?: true
    attribute :timestamp, {:utc_datetime, [type: :utc]}, default: fn _ -> DateTime.utc_now() end
    attribute :is_streaming, :boolean, default: false
    attribute :thinking_content, :text, allow_nil?: true
  end
  
  actions do
    defaults [:read, :create, :update, :destroy]
  end
  
  permissions do
    rule :anyone, [:read, :create]
  end
  
end()