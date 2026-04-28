defmodule MyAppEx do
  @moduledoc """
  Ex helper module for terminal operations.

  Provides convenience functions for terminal interactions.
  """

  @spec run(String.t(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def run(command, shell) do
    Port.execute({shell, command}, :normal)
  end

  @spec write(String.t(), String.t()) :: :ok
  def write(port, data) do
    Port.write(port, data)
  end

  @spec read(String.t()) :: binary | no_return
  def read(port) when is_binary(port) do
    Port.read(port)
  end

  @spec close(String.t()) :: :ok
  def close(port) when is_binary(port) do
    Port.close(port)
  end

  @spec spawn(String.t()) :: {:ok, binary()}
  def spawn(shell) do
    Port.open({:spawn, shell, [], [:binary]}, [:read, write])
  end

end
