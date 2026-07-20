defmodule SwEx.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Redix, {System.get_env("REDIS_URL", "redis://localhost:6379"), [name: :redix]}}
    ]

    opts = [strategy: :one_for_one, name: SwEx.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
