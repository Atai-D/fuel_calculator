# Fuel Calculator (Elixir)

Stateless, purely-functional implementation of NASA’s sample “fuel calculator” back-end test.

## Features

- Pure functions in `FuelCalculator` – easy to test, no hidden state
- Recursive mass accumulation with tail-safe loops (handles any route length)
- OTP layer (`FuelCalculator.Service`) so callers can use a supervised GenServer
- Supervision tree (`FuelCalculator.Supervisor` → `FuelCalculator.Service`)
- Fully automated test-suite covering all sample missions and edge-cases
- Credo added for style / static analysis (`mix credo --strict`)

## Getting started

```bash
# fetch deps and compile
mix deps.get
mix compile

# run test-suite (ExUnit)
mix test

# optional – lint / style check (Credo)
mix credo --strict
```

### Interactive usage

```elixir
iex -S mix

route = [
  {:launch, "earth"}, {:land, "moon"},
  {:launch, "moon"},  {:land, "earth"}
]

# pure API
FuelCalculator.calculate_fuel(28_801, route)
# ⇒ {:ok, 51_951}

# GenServer API (global instance started by the application supervisor)
FuelCalculator.Service.fuel(28_801, route)
# ⇒ {:ok, 51_951}
```

## Design notes

- **Stateless GenServer** – exists only to satisfy the guideline; keeps interface stable and lets OTP restart the process if it ever crashes.
- **53 kg discrepancy** – the specification sheet states 51 898 kg for the Apollo-11 route. Applying the given formulas strictly yields 51 951 kg (confirmed manually and by code). The calculator returns the mathematically correct value.

## Running via mix run

```bash
mix run -e 'IO.inspect FuelCalculator.Service.fuel(75432, [
  {:launch,"earth"},{:land,"moon"},{:launch,"moon"},
  {:land,"mars"},{:launch,"mars"},{:land,"earth"}
])'
```

## CI (optional)

If you use GitHub, add a workflow similar to:

```yaml
name: CI
on: [push]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: erlef/setup-elixir@v1
        with:
          elixir-version: 1.14
          otp-version: 25
      - run: mix deps.get
      - run: mix test
      - run: mix credo --strict
```
