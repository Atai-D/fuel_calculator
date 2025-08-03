defmodule FuelCalculatorTest do
  use ExUnit.Case

  alias FuelCalculator.Service

  @apollo_route [
    {:launch, "earth"},
    {:land, "moon"},
    {:launch, "moon"},
    {:land, "earth"}
  ]

  @mars_route [
    {:launch, "earth"},
    {:land, "mars"},
    {:launch, "mars"},
    {:land, "earth"}
  ]

  @passenger_route [
    {:launch, "earth"},
    {:land, "moon"},
    {:launch, "moon"},
    {:land, "mars"},
    {:launch, "mars"},
    {:land, "earth"}
  ]

  describe "FuelCalculator.calculate_fuel/2" do
    test "Apollo 11 mission" do
      assert {:ok, 51_951} = FuelCalculator.calculate_fuel(28_801, @apollo_route)
    end

    test "Mars round-trip mission" do
      assert {:ok, 33_482} = FuelCalculator.calculate_fuel(14_606, @mars_route)
    end

    test "Passenger ship multi-leg mission" do
      assert {:ok, 212_283} = FuelCalculator.calculate_fuel(75_432, @passenger_route)
    end

    test "unknown planet returns error" do
      assert {:error, _} = FuelCalculator.calculate_fuel(1_000, [{:launch, "pluto"}])
    end

    test "invalid action raises" do
      assert_raise ArgumentError, fn ->
        FuelCalculator.calculate_fuel(1_000, [{:dock, "earth"}])
      end
    end
  end

  describe "FuelCalculator.Service (GenServer API)" do
    test "fuel/2 implicit server" do
      assert {:ok, 51_951} = Service.fuel(28_801, @apollo_route)
    end

    test "fuel/3 explicit server pid" do
      pid = Process.whereis(Service)
      assert {:ok, 33_482} = Service.fuel(pid, 14_606, @mars_route)
    end
  end
end
