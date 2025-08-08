defmodule Sms.MixProject do
  use Mix.Project

  def project do
    [
      app: :sms,
      version: "0.1.0",
      elixir: "~> 1.14",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      consolidate_protocols: Mix.env() != :dev,
      aliases: aliases(),
      deps: deps()
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Sms.Application, []},
      extra_applications: [:logger, :runtime_tools]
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
      {:igniter, "~> 0.6", only: [:dev, :test]},
      # {:picosat_elixir, "~> 0.2.3"},
      {:simple_sat, "~> 0.1.3"},
      {:absinthe_phoenix, "~> 2.0"},
      {:sourceror, "~> 1.8", only: [:dev, :test]},
      {:oban, "~> 2.0"},
      {:ash_paper_trail, "~> 0.5"},
      {:ash_archival, "~> 1.0"},
      {:ash_oban, "~> 0.4"},
      {:ash_postgres, "~> 2.0"},
      {:ash_graphql, "~> 1.0"},
      {:ash, "~> 3.0"},
      # {:ash_graphql, github: "ash-project/ash_graphql", branch: "main"},
      # {:ash, github: "ash-project/ash", branch: "main", override: true},
      # Default phoenix
      {:phoenix, "~> 1.7.21"},
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.10"},
      {:postgrex, ">= 0.0.0"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.26"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.1.1"},
      {:bandit, "~> 1.5"},
      ##
      {:recase, "~> 0.7.0"},
      {:poison, "~> 5.0"},
      {:ex_aws, "~> 2.5.3"},
      {:ex_aws_s3, "~> 2.5.3"},
      {:ex_aws_lambda, "~> 2.1"},
      {:sweet_xml, "~> 0.7.4"},
      {:dotenv_parser, "~> 2.0", runtime: Mix.env() == :dev},
      {:cors_plug, "~> 3.0"},
      {:timex, "~> 3.7.11"},
      {:joken_jwks, "~> 1.7"},
      {:sqids, "~> 0.1.3"},
      {:telegram, github: "visciang/telegram", tag: "2.0.0"}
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
      setup: ["deps.get", "ash.setup", "run priv/repo/seeds.exs"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ash.setup --quiet", "test"]
    ]
  end
end
