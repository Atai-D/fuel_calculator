defmodule FuelCalculator.Service do
  @moduledoc """
  GenServer wrapper around `FuelCalculator` pure functions.

  The GenServer itself is **stateless** – it only delegates calls to the
  pure calculator module.  It exists to satisfy the guideline that the
  calculation logic be exposed as an OTP service so that it can be
  supervised and restarted if it were ever to crash.
  """

  use GenServer

  # ------------------------------------------------------------------
  #  Public API
  # ------------------------------------------------------------------

  @doc """
  Starts the calculator service under an arbitrary supervisor or in
  isolation (mainly for tests).
  """
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, :ok, Keyword.put_new(opts, :name, __MODULE__))
  end

  @doc """
  Calculates total fuel for a `route`.

  Two calling styles are supported:

      # implicit – use the globally registered name (recommended)
      iex> FuelCalculator.Service.fuel(28_801, [{:launch, "earth"}, {:land, "moon"}])
      {:ok, _fuel}

      # explicit – pass a PID or custom registered name
      iex> FuelCalculator.Service.fuel(FuelCalculator.Service, 28_801, route)
      {:ok, _fuel}
  """
  def fuel(pid, mass, route) when is_pid(pid) or is_atom(pid) do
    GenServer.call(pid, {:fuel, mass, route})
  end

  def fuel(mass, route), do: fuel(__MODULE__, mass, route)

  # ------------------------------------------------------------------
  #  GenServer callbacks
  # ------------------------------------------------------------------

  @impl true
  def init(:ok), do: {:ok, nil}

  @impl true
  def handle_call({:fuel, mass, route}, _from, state) do
    reply = FuelCalculator.calculate_fuel(mass, route)
    {:reply, reply, state}
  end
end
