mix phx.new sms --no-tailwind --no-mailer --no-live --no-html --no-esbuild --no-dashboard --no-assets
mix igniter.install ash ash_graphql ash_postgres ash_authentication ash_authentication_phoenix ash_oban ash_archival ash_paper_trail --yes

# Notices:

# * A `min_pg_version/0` function has been defined in
#   `Chaktorung.Repo` automatically.

#   You may wish to update this configuration. It should
#   be set to the lowest version that your application
#   expects to be run against.

# * Ash.Policy.Authorizer requires a SAT solver (Boolean Satisfiability Solver). This solver is used to
#   check policy requirements to answer questions like "Is this user allowed to do this action?" and
#   "What filter must be applied to this query to show only the allowed records a user can see?".

#   We have installed `:picosat_elixir` by default. This can occasionally cause problems for some users.
#   If you have issues, you can rerun the command with `--sat-solver simple_sat`, or change the dependency
#   manually. `:simple_sat` is a less performant solver, but will work anywhere Elixir works. We suggest
#   getting `:picosat_elixir` working at some point.

# * Don't forget to add at least one authentication strategy!

#   You can use the task `mix ash_authentication.add_strategy`, or
#   view the docs at https://hexdocs.pm/ash_authentication/get-started.html
