# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :instagrain,
  ecto_repos: [Instagrain.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configures the endpoint
config :instagrain, InstagrainWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Phoenix.Endpoint.Cowboy2Adapter,
  render_errors: [
    formats: [html: InstagrainWeb.ErrorHTML, json: InstagrainWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Instagrain.PubSub,
  live_view: [signing_salt: "1XktFJAo"]

# Configures the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :instagrain, Instagrain.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.24.2",
  instagrain: [
    args:
      ~w(js/app.js --bundle --target=es2017 --outdir=../priv/static/assets --external:/fonts/* --external:/images/*),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "3.4.17",
  instagrain: [
    args: ~w(
      --config=tailwind.config.js
      --input=css/app.css
      --output=../priv/static/assets/app.css
    ),
    cd: Path.expand("../assets", __DIR__)
  ]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Pin ex_aws's HTTP client so a future default change can't silently break
# uploads. Req (Finch/Mint underneath) since 2026-11: hackney 1.x, the client
# before, has open security advisories that are only fixed in 4.x, and ex_aws
# accepts hackney 1.x only. The 30 s receive timeout is kept from the hackney
# setup (slow paths to the object store).
config :ex_aws,
  http_client: ExAws.Request.Req,
  req_opts: [receive_timeout: 30_000]

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
