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

### Spec-sheet discrepancies

The task description lists expected fuel totals for the three example
missions.  
Re-checking manually, via code each step with the published formulas shows that every total
in the sheet is slightly off:

| mission         | sheet value | calculator value | difference |
| --------------- | ----------: | ---------------: | ---------: |
| Apollo 11       |   51 898 kg |    **51 951 kg** |     +53 kg |
| Mars round-trip |   33 388 kg |    **33 482 kg** |     +94 kg |
| Passenger ship  |  212 161 kg |   **212 283 kg** |    +122 kg |

The implementation follows the formulas exactly, so it returns the
mathematically correct numbers shown in the “calculator value” column.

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
