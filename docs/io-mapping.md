# I/O Mapping Template

Replace every `TBD` after the exact PLC and remote-I/O configuration is selected. Confirm active polarity, electrical type, channel diagnostics, and terminal number from the Festo hardware configuration.

## Digital inputs

| Tag | Description | Field device / contact | PLC address | Normal state | Fail state / response | Test evidence |
|---|---|---|---|---|---|---|
| `SafetyChainHealthy` | Safety relay auxiliary feedback | Safety relay aux | TBD | 1 | 0 → fault and hardwired energy removal | TBD |
| `EntrySensor` | Vehicle detected at entry | Installed Festo sensor; exact model TBD | TBD | 0 clear | Stuck/disagree → inhibit start | TBD |
| `ZonePrewash` | Vehicle at pre-wash index | Installed Festo sensor; exact model TBD | TBD | 0 | Timeout → fault | TBD |
| `ZoneSoap` | Vehicle at soap index | Installed Festo sensor; exact model TBD | TBD | 0 | Timeout → fault | TBD |
| `ZoneBrush` | Vehicle at brush index | Installed Festo sensor; exact model TBD | TBD | 0 | Timeout → fault | TBD |
| `ZoneRinse` | Vehicle at rinse index | Installed Festo sensor; exact model TBD | TBD | 0 | Timeout → fault | TBD |
| `ZoneDry` | Vehicle at dryer index | Installed Festo sensor; exact model TBD | TBD | 0 | Timeout → fault | TBD |
| `ExitSensor` | Vehicle cleared exit | Installed Festo sensor; exact model TBD | TBD | 0 | Timeout → fault | TBD |
| `SumpLow` | Low-level/dry-run threshold active | Float switch | TBD | TBD | Active inhibits pump | TBD |
| `SumpHigh` | High-level threshold active | Float switch | TBD | TBD | Active inhibits inflow/top-up | TBD |
| `ConveyorOL` | Conveyor drive overload/trip | Drive/overload aux | TBD | 0 | Active → fault | TBD |
| `BrushOL` | Brush overload/trip | Overload aux | TBD | 0 | Active → fault | TBD |
| `PumpOL` | Pump overload/trip | Overload aux | TBD | 0 | Active → fault | TBD |

## Digital outputs

| Tag | Load | Interface / rail | PLC address | Safe default | Interlock / feedback |
|---|---|---|---|---|---|
| `Conveyor` | Conveyor drive enable | Relay/drive, rated rail TBD | TBD | OFF | Chain healthy, no fault; drive ready |
| `PrewashPump` | Pre-wash pump | Relay/contactor, 12/24 V TBD | TBD | OFF | Zone + water level + overload |
| `SoapValve` | Soap dosing valve | Interposing relay | TBD | OFF | Zone + chemical supply |
| `BrushMotor` | Brush motor enable | Contactor/drive | TBD | OFF | Guard/safety permissive, overload clear |
| `RinsePump` | Rinse pump | Relay/contactor | TBD | OFF | Zone + low-level clear |
| `Dryer` | Blower enable | Contactor/drive | TBD | OFF | Dryer zone + thermal/overload clear |
| `ReclaimTransfer` | Filter transfer pump | Relay/contactor | TBD | OFF | Low level clear, high destination clear |
| `FreshTopupValve` | Fresh water makeup valve | Interposing relay | TBD | OFF | Low demand AND high-level clear |

## Signal design checklist

- Mark sink/source type, nominal and maximum voltage/current, common reference, cable/connector, terminal and wire number.
- Document sensor response to broken wire, loss of supply, short circuit, contamination, and misalignment.
- Use distinct named zone inputs or a pulse/index scheme; avoid ambiguous shared-zone behavior.
- Record force state, PLC stop state, and power recovery state for each output.
- Allocate analog channels (pressure, flow, turbidity, tank level) separately if added; do not imply floats provide continuous level measurement.
