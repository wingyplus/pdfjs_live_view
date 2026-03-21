# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :pdfjs_example,
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :pdfjs_example, PdfjsExampleWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: PdfjsExampleWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: PdfjsExample.PubSub,
  live_view: [signing_salt: "2VQQ/wGa"]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.1.12",
  pdfjs_example: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__)
  ]

# Configure bun
config :bun,
  version: "1.3.11",
  default: [
    args: ~w(build js/app.js --bundle --outdir=../priv/static/assets/js),
    cd: Path.expand("../assets", __DIR__),
    env: %{
      "NODE_PATH" =>
        Enum.join([Path.expand("../deps", __DIR__), Mix.Project.build_path()], ":")
    }
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
