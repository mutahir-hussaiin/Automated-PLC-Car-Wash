# System Architecture

## Control boundary

The Festo PLC is the process sequence owner. The miniature is a physical, scratch-built prototype and uses Festo sensors for vehicle/zone detection. Inputs are conditioned 24 V PNP signals and monitored drive/overload contacts; output commands pass through appropriately rated interposing devices. 24 V and 12 V supplies are separated and fused by branch. Inductive loads receive suppression appropriate to the switched DC load and relay manufacturer. Record the exact as-built models and terminal assignments in the I/O map. Protective earth, bonding, enclosure, cable routing, and isolation are detailed in the approved electrical design.

## Operating layers

1. **Safety layer:** hardwired E-stop/safety relay or safety controller, guard interlocks as required, contactor feedback, and hazardous-energy removal.
2. **Basic control:** PLC state machine, process interlocks, timeouts, fault latches, and HMI diagnostics.
3. **Water process:** sump monitoring, sedimentation/oil separation, mechanical filtration, carbon filtration, transfer and makeup control.
4. **Supervisory/HIL:** FlexSim/OIP visualization through OPC UA or Modbus TCP. Twin commands are confined to test inputs; hardware safety remains independent.

## Modes and authority

| Mode | PLC control | Twin role | Physical outputs |
|---|---|---|---|
| Offline simulation | Mock/reference logic | Drives synthetic process inputs | Disconnected |
| HIL test | Physical PLC runs test project | Observes and injects approved test inputs | Inhibit or explicit supervised test path |
| Physical operation | PLC reads actual I/O | Read-only monitoring | Enabled through interlocks and independent safety chain |

Use a keyed/controlled mode selector and validated PLC logic. A software flag or network message alone is not adequate to authorize hazardous output energy.

## Water flow concept

Collection sump → Stage 1 sedimentation/oil baffle → Stage 2 mesh/sand media → Stage 3 activated carbon → reclaimed-water storage/use point. Fresh water is makeup under level demand and maximum-level inhibition. Provide bypass/isolation, drain, overflow routing, sampling points, maintenance access, and a defined disposal path in the fabrication design.
