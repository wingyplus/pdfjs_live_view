import Config

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :pdfjs_example, PdfjsExampleWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "D9GO975KyBSQVxyX/JYqewpMTOTn8xI2/dmU0UT0uWF7ke8/CaEfiMsNbVdrhGds",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true
