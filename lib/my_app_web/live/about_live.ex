defmodule MyAppWeb.AboutLive do
  @moduledoc """
  About LiveView for displaying credits and information.

  Displays application version, credits, and helpful links.

  ## Usage
  ```elixir
  MyAppWeb.AboutLive,
    live: true,
    template: "about.html",
    layout: MyAppWeb.Layouts,
    version: "1.0.0"
  ```
  """

  use MyAppWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def handle_event("show_changelog", %{}, socket) do
    {:noreply, socket}
  end

  def handle_event("show_about", %{}, socket) do
    {:noreply, socket |> assign(:show_about, true)}
  end

  def handle_event("show_credits", %{}, socket) do
    {:noreply, socket |> assign(:show_credits, true)}
  end

  def handle_info({:version}, socket) do
    {:noreply, socket}
  end
end
