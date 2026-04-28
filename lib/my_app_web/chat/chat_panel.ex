defmodule Desk.CLI do
  use Mix.Project
  alias Mix.Tasks.{Install,Deps,Clean,Update,Setup,Setup,Migrate,CreateLiveView,New,Run,Scaffold}

  def run do
    System.cmd("mix", ["new", "CLI", "--no-umbrella", "--app", "CLI"], into: :string)
    System.cmd("mix", ["new", ".", "--no-umbrella", "--app", "CLI"], into: :string, cwd: "CLI")
  end
end