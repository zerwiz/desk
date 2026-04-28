defmodule MyApp.Shelf do
  @moduledoc """
  Shelf module
  Manages file buffers and temporary storage
  """
  
  require Logger
  
  use Agent
  
  @doc "start_link/1 - Start a shelf component"
  def start_link(opts) do
    Agent.start_link(fn -> %{} end, name: opts[:name] || :shelf)
  end
  
  @doc "put/2 - Store an item in shelf"
  def put(item_id, content \\ []) do
    Agent.update(self(), fn shelf ->
      Map.put(shelf, item_id, content)
    end)
  end
  
  @doc "get/1 - Get an item from shelf"
  def get(item_id) do
    Agent.get(self(), fn shelf -> Map.get(shelf, item_id, []) end)
  end
  
  @doc "remove/1 - Remove an item from shelf"
  def remove(item_id) do
    Agent.update(self(), fn shelf ->
      Map.delete(shelf, item_id)
    end)
  end
  
  @doc "items/0 - Get all items in shelf"
  def items do
    Agent.get(self(), fn shelf -> shelf end)
  end
  
  @doc "clear/0 - Clear all items"
  def clear do
    Agent.update(self(), fn _ -> %{} end)
  end
  
end
