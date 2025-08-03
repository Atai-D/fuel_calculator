defmodule FuelCalculator.Supervisor do
  @moduledoc """
  Top-level supervisor that starts and monitors the calculator GenServer.

  • `strategy :one_for_one` – if the service crashes only it is restarted.
  • `max_restarts: 3`, `max_seconds: 5` – after three crashes in five
    seconds the supervisor gives up and terminates, delegating the
    decision to its own parent (usually the application supervisor).
  """
  use Supervisor

  def start_link(_args \\ []), do: Supervisor.start_link(__MODULE__, :ok, name: __MODULE__)

  @impl true
  def init(:ok) do
    children = [
      {FuelCalculator.Service, []}
    ]

    Supervisor.init(children, strategy: :one_for_one, max_restarts: 3, max_seconds: 5)
  end
end
