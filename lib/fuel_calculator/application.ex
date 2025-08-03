defmodule FuelCalculator.Application do
  @moduledoc """
  OTP application entry point that boots the calculator supervisor.
  """
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {FuelCalculator.Supervisor, []}
    ]

    opts = [strategy: :one_for_one, name: FuelCalculator.RootSupervisor]
    Supervisor.start_link(children, opts)
  end
end
