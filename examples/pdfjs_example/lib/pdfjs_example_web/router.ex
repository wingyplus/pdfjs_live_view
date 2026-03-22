defmodule PdfjsExampleWeb.Router do
  use PdfjsExampleWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {PdfjsExampleWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", PdfjsExampleWeb do
    pipe_through :browser

    live "/", PdfLive
    live "/viewer", PdfViewerLive
  end

  scope "/api", PdfjsExampleWeb do
    pipe_through :api
  end
end
