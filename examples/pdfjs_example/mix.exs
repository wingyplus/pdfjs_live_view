defmodule PdfjsExample.MixProject do
  use Mix.Project

  def project do
    [
      app: :pdfjs_example,
      version: "0.1.0",
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {PdfjsExample.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, github: "phoenixframework/phoenix", tag: "v1.8.5", override: true},
      {:phoenix_live_view, github: "phoenixframework/phoenix_live_view", tag: "v1.1.27", override: true},
      {:phoenix_html, github: "phoenixframework/phoenix_html", tag: "v4.3.0", override: true},
      {:phoenix_pubsub, github: "phoenixframework/phoenix_pubsub", tag: "v2.2.0", override: true},
      {:phoenix_template, github: "phoenixframework/phoenix_template", tag: "v1.0.4", override: true},
      {:plug, github: "elixir-plug/plug", tag: "v1.19.1", override: true},
      {:plug_crypto, github: "elixir-plug/plug_crypto", tag: "v2.1.1", override: true},
      {:bandit, github: "mtrudel/bandit", tag: "1.10.3", override: true},
      {:thousand_island, github: "mtrudel/thousand_island", tag: "1.4.3", override: true},
      {:websock, github: "phoenixframework/websock", tag: "0.5.3", override: true},
      {:websock_adapter, github: "phoenixframework/websock_adapter", tag: "0.5.9", override: true},
      {:jason, github: "michalmuskala/jason", tag: "v1.4.4", override: true},
      {:mime, github: "elixir-plug/mime", tag: "v2.0.7", override: true},
      {:telemetry, github: "beam-telemetry/telemetry", tag: "v1.4.1", override: true},
      {:telemetry_metrics, github: "beam-telemetry/telemetry_metrics", tag: "v1.1.0", override: true},
      {:telemetry_poller, github: "beam-telemetry/telemetry_poller", tag: "v1.3.0", override: true},
      {:dns_cluster, github: "phoenixframework/dns_cluster", tag: "v0.2.0", override: true},
      {:nimble_pool, github: "dashbitco/nimble_pool", tag: "v1.1.0", override: true},
      {:hpax, github: "elixir-mint/hpax", tag: "v1.0.3", override: true},
      {:tailwind, github: "phoenixframework/tailwind", tag: "v0.4.1", runtime: Mix.env() == :dev, override: true},
      {:bun, github: "crbelaus/bun", tag: "v2.0.0", override: true},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:pdfjs_live_view, path: "../../"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "assets.setup", "assets.build"],
      "assets.setup": ["tailwind.install --if-missing", "bun.install --if-missing"],
      "assets.build": ["compile", "tailwind pdfjs_example", "bun default"],
      "assets.deploy": [
        "tailwind pdfjs_example --minify",
        "phx.digest"
      ],
      precommit: ["compile --warnings-as-errors", "deps.unlock --unused", "format", "test"]
    ]
  end
end
