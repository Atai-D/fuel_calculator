defmodule FuelCalculator do
  @moduledoc """
  NASA Fuel Calculator for interplanetary missions.

  Calculates fuel requirements for launching from and landing on planets
  in the solar system, taking into account that fuel adds weight and
  requires additional fuel calculations.
  """

  # Planet gravity constants (m/s²)
  @planet_gravities %{
    "earth" => 9.807,
    "moon" => 1.62,
    "mars" => 3.711
  }

  # Pre-calculated constants for fuel formulas
  @launch_multiplier 0.042
  @launch_subtractor 33
  @land_multiplier 0.033
  @land_subtractor 42

  @doc """
  Calculates the total fuel required for a complete flight mission.

  ## Parameters
  - mass: The mass of the spacecraft in kg
  - route: List of tuples with action and planet, e.g. [{:launch, "earth"}, {:land, "moon"}]

  ## Returns
  - {:ok, total_fuel} on success
  - {:error, "Unknown gravity for planet: planet_name"} on validation failure

  ## Examples

      iex> FuelCalculator.calculate_fuel(28801, [{:launch, "earth"}, {:land, "moon"}, {:launch, "moon"}, {:land, "earth"}])
      {:ok, 51898}

      iex> FuelCalculator.calculate_fuel(14606, [{:launch, "earth"}, {:land, "mars"}, {:launch, "mars"}, {:land, "earth"}])
      {:ok, 33388}
  """
  def calculate_fuel(mass, route) when is_number(mass) and is_list(route) do
    case accumulate_mass(mass, route) do
      {:ok, total_mass} -> {:ok, total_mass - mass}
      {:error, reason} -> {:error, reason}
    end
  end

  @doc """
  Recursive helper that walks the route and
  returns {:ok, final_mass} or {:error, reason}.
  """
  defp accumulate_mass(current_mass, []) do
    {:ok, current_mass}
  end

  defp accumulate_mass(current_mass, [{action, planet} | rest]) do
    case get_gravity(planet) do
      nil ->
        {:error, "Unknown gravity for planet: #{planet}"}

      gravity ->
        fuel_needed = fuel_for_step(current_mass, action, gravity)
        accumulate_mass(current_mass + fuel_needed, rest)
    end
  end

  # explicit action validation
  defp fuel_for_step(mass, :launch, g), do: calculate_launch_fuel(mass, g)
  defp fuel_for_step(mass, :land, g), do: calculate_landing_fuel(mass, g)

  defp fuel_for_step(_, action, _),
    do:
      raise(
        ArgumentError,
        "unknown action #{inspect(action)} (expected :launch or :land)"
      )

  @doc """
  Calculates launch fuel using the formula: mass * gravity * 0.042 - 33 (rounded down)
  """
  def calculate_launch_fuel(mass, gravity) do
    base_fuel = trunc(mass * gravity * @launch_multiplier - @launch_subtractor)

    if base_fuel <= 0,
      do: 0,
      else: base_fuel + additional_fuel_loop(base_fuel, gravity, :launch, 0)
  end

  @doc """
  Calculates landing fuel using the formula: mass * gravity * 0.033 - 42 (rounded down)
  """
  def calculate_landing_fuel(mass, gravity) do
    base_fuel = trunc(mass * gravity * @land_multiplier - @land_subtractor)

    if base_fuel <= 0,
      do: 0,
      else: base_fuel + additional_fuel_loop(base_fuel, gravity, :land, 0)
  end

  defp additional_fuel_loop(need, _g, _action, acc) when need <= 0, do: acc

  defp additional_fuel_loop(need, g, :launch, acc) do
    next = trunc(need * g * @launch_multiplier - @launch_subtractor)
    additional_fuel_loop(next, g, :launch, acc + need)
  end

  defp additional_fuel_loop(need, g, :land, acc) do
    next = trunc(need * g * @land_multiplier - @land_subtractor)
    additional_fuel_loop(next, g, :land, acc + need)
  end

  @doc """
  Gets the gravity value for a given planet.
  """
  def get_gravity(planet) do
    Map.get(@planet_gravities, String.downcase(planet))
  end
end
