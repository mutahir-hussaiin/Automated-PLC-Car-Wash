# Ladder Logic Design Notes

Convert these networks into the target CODESYS LD project and have a second engineer review them. Exact addresses and timer presets remain project parameters.

| Network | Rung intent | Reset / review points |
|---|---|---|
| 1 — Safety status | Read safety relay feedback; use it as a permissive and fault input | Hardwired safety output independently removes hazardous energy; PLC reset never resets E-stop |
| 2 — Start/stop | Rising edge of Start, only from `IDLE`, entry present, chain healthy, no overload | Stop behavior must be defined as controlled or immediate stop per risk assessment |
| 3 — Step latch | One-hot step bits for PREWASH→SOAP→BRUSH→RINSE→DRY→EXIT | Use mutually exclusive transitions; sensor edge/debounce and zone identity need hardware design |
| 4 — Watchdog | TON on active zone; timeout sets fault latch | Separate timers per zone if cycle durations differ |
| 5 — Output decode | Step + permissive + no-fault drives each output | Default outputs OFF on PLC stop/startup, comms loss, or invalid state |
| 6 — Water permissives | Low float inhibits dry-running pumps; high float inhibits inflow; top-up only on low and not high | Add hysteresis or two-level demand logic if one float chatters |
| 7 — Overload/fault latch | Any overload, E-stop feedback loss, or timeout latches cause and blocks restart | Reset only after cause clears and deliberate operator reset |
| 8 — Diagnostics | Expose step, fault code, sensor health, mode, and comms watchdog | HMI/twin diagnostics cannot override safety outputs |

Reference fault codes: `1` safety feedback lost, `2` conveyor overload, `3` brush overload, `4` pump overload, `5` stop request, `6` zone watchdog. Add sensor disagreement, tank overflow, drive fault, and communication timeout codes as hardware is defined.

## Required design decisions

- Is the conveyor continuous or indexed? The sample uses zone confirmation transitions and requires a well-defined zone sensor convention.
- Are `ZoneSensor` signals distinct per zone? A single sensor held high can skip multiple states in one PLC scan. Prefer distinct sensors/edges or a sequenced index pulse and debouncing.
- Are pumps enabled only at the relevant zone? Tie water output demand to position and pressure/flow interlocks as needed.
- Define power-up behavior, retentive/non-retentive variables, watchdogs, and restart inhibition after brownout.
