# Automated Car Washing Station with Recyclable Water

![PLC](https://img.shields.io/badge/PLC-Festo-005A9C)
![IDE](https://img.shields.io/badge/IDE-CODESYS%20%7C%20Ladder-orange)
![Project](https://img.shields.io/badge/project-built%20miniature%20prototype-success)

A hand-built miniature automatic car washing station controlled by a Festo PLC. The physical model combines lab photodiode/proximity vehicle detection, conveyor indexing, wash and dry actuators, and a closed-loop water recovery train. Festo sensors are used on the prototype; exact sensor part numbers and physical PLC terminal addresses are not recorded in the files inspected so far.

This repository contains engineering documentation, a vendor-neutral Structured Text control reference for conversion to the target CODESYS Ladder Diagram project, and a mock Modbus TCP map/server for offline HIL integration. **No native CODESYS .project or .projectarchive file was present in the inspected directory.** The .st reference is not a drop-in compiled application; map it to the exact Festo CPU/I/O configuration before use.

> **Safety:** The E-stop and hazardous-energy isolation must be implemented in an appropriately rated hardwired safety circuit. The standard PLC program, HMI, OPC UA, and Modbus TCP are not safety functions. Use the risk assessment, guarding, protective devices, and qualified commissioning review appropriate to the machine.

## Hardware and software

| Item | Project specification | As-built detail to record |
|---|---|---|
| Controller | Festo PLC | Exact CPU, firmware, and I/O modules: TBD |
| IDE / language | CODESYS or Festo CODESYS environment; Ladder Logic target | IDE/runtime versions: TBD |
| Vehicle sensing | Lab photodiode / proximity sensing; Festo sensors are installed | Exact sensor type, model, range, polarity, and quantity: TBD |
| Inputs | Start/stop/reset, safety-chain feedback, entry/zone/exit detection, sump floats, overload feedback | Terminal/channel addresses: TBD |
| Outputs | Conveyor, pre-wash pump, soap valve, brush motor, rinse pump, dryer, reclaim transfer pump, fresh-water top-up valve | Output module/channel and interface ratings: TBD |
| Power/interface | 24 V DC and (where the selected loads require it) 12 V DC, interposing relay bank, load suppression | SMPS sizes, fuse schedule, relay models: TBD |
| Water train | Stage 1 settling/oil baffle → Stage 2 mesh/sand filtration → Stage 3 activated carbon | Tank sizes, pump ratings, filter media: TBD |
| Digital twin | FlexSim 2027 / OIP integration target; OPC UA or Modbus TCP | Endpoint, node/register map, tested version: TBD |

## Repository structure

~~~text
.gitignore
README.md
LICENSE
docs/
  architecture.md
  io-mapping.md
  workflow/                 # Architecture, fabrication, wiring, logic, commissioning templates
plc_logic/
  wash_controller.st        # Vendor-neutral sequence reference, not a compiled CODESYS project
  ladder-logic.md           # LD rung intent and conversion notes
  README.md
schematics/
  README.md                 # Drawing package guidance; approved CAD sheets not yet included
simulation/
  mock_modbus_server.py     # Offline Modbus TCP register image
  modbus_map.json
  opcua-map.md
  requirements.txt
  README.md
~~~

The current repository includes textual references and templates. Add approved as-built electrical drawings, a native CODESYS project/archive, and validated sensor/actuator schedules when available. Avoid checking in controller passwords, certificates/private keys, or machine-specific access tokens.

## Input/output mapping

The files define the tags below. Physical Festo channel addresses are TBD because no readable native I/O configuration or terminal schedule was present. See [docs/io-mapping.md](docs/io-mapping.md) for the editable point-by-point sheet. Register offsets in simulation/modbus_map.json are **mock simulation offsets**, not PLC hardware addresses.

### Digital inputs

| Tag | Function | Physical address |
|---|---|---|
| StartPB | Start wash cycle | TBD |
| StopPB | Stop request | TBD |
| ResetPB | Fault reset request | TBD |
| SafetyChainHealthy | Feedback from hardwired E-stop/safety chain; not an E-stop output | TBD |
| EntrySensor | Photodiode/proximity vehicle detection at entry | TBD |
| ZonePrewash, ZoneSoap, ZoneBrush | Vehicle/zone position detection | TBD |
| ZoneRinse, ZoneDry, ExitSensor | Vehicle/zone and exit-clear detection | TBD |
| SumpLow, SumpHigh | Dry-run and high-level/overflow float interlocks | TBD |
| ConveyorOL, BrushOL, PumpOL | Drive/overload trip feedback | TBD |

### Digital outputs

| Tag | Actuator | Physical address |
|---|---|---|
| Conveyor | Conveyor drive enable | TBD |
| PrewashPump | Pre-wash pump | TBD |
| SoapValve | Soap dosing valve | TBD |
| BrushMotor | Rotating wash brush | TBD |
| RinsePump | Rinse pump | TBD |
| Dryer | Blower/dryer | TBD |
| ReclaimTransfer | Water filtration/transfer pump | TBD |
| FreshTopupValve | Fresh-water makeup valve | TBD |

Do not infer a live hardware address from a tag name or Modbus mock offset. Fill addresses after checking the exact Festo project device tree, module order, wiring terminals, signal polarity, and electrical drawings.

## Operating sequence

1. **Idle and permissives:** outputs remain off until start is requested, a vehicle is detected, overloads are clear, and the safety-chain feedback is healthy. The hardwired E-stop chain independently removes hazardous energy.
2. **Entry / pre-wash:** entry and zone sensing starts the cycle; the conveyor indexes the miniature vehicle and the pre-wash pump sprays.
3. **Soap:** the soap valve applies detergent at the soap zone.
4. **Brush:** the rotating brush runs while the vehicle is at the brush station.
5. **Rinse:** the rinse pump supplies the rinse station from the reclaimed-water supply when level permissives allow.
6. **Dry:** the blower operates at the drying zone.
7. **Exit:** conveyor movement continues until the exit sensor confirms the vehicle has cleared, then the sequence returns to idle.
8. **Fault:** loss of safety feedback, overload, or a zone timeout latches a fault and de-energizes PLC-commanded outputs. Inspect and correct the cause before reset.

### Closed-loop water recycling

Collected wash water passes through **Stage 1 sedimentation and an oil baffle**, **Stage 2 mesh/sand mechanical filtration**, and **Stage 3 activated carbon filtration** before return to the reuse supply. Low-level protection prevents pump dry running. A high-level switch inhibits inflow/top-up and signals an overflow condition. Fresh-water top-up is allowed only on low-level demand while the high-level switch is clear. Add suitable hysteresis, valve timeout, overflow routing, media maintenance, and water-quality checks in the as-built design.

## Safety and E-stop notes

- E-stop devices and hazardous-energy removal belong in an independent, appropriately rated hardwired safety circuit; SafetyChainHealthy is only PLC feedback.
- Guard the conveyor, rotating brush, pumps, and blower as required by the risk assessment. Provide overload protection, branch fusing, service disconnects, and appropriate suppression for inductive loads.
- On safety feedback loss, overload, stop request, or sequence timeout, the reference controller drops commanded outputs and requires a reset after the fault clears. Validate the actual stop behavior against the risk assessment and hardware.
- Start commissioning with hazardous actuators disconnected or inhibited; validate I/O, protection, E-stop operation, water containment, dry-run and overflow interlocks before a wet cycle.
- HIL and simulation traffic must never bypass hardware interlocks or directly command hazardous outputs in physical mode.

## CODESYS and simulation notes

plc_logic/wash_controller.st documents a sequence using these tags and illustrative 45-second zone watchdogs. Convert/recreate it in Ladder Diagram for the selected Festo CPU, verify timer and edge semantics, and tune all presets. The included Modbus server defaults to loopback port 1502 and is only a mock register image; its offsets are not the PLC I/O map.

To run the mock server from this repository root on Windows:

~~~powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r simulation\requirements.txt
python simulation\mock_modbus_server.py --host 127.0.0.1 --port 1502
~~~

## GitHub preparation

Repository name requested: automated-car-wash-plc. Visibility requested: **public**. No valid remote URL was supplied; YOUR-USERNAME in the prompt is a placeholder. The local preparation will stop after staging so you can review the full status and staged file list. No commit, repository creation, or push is performed until you confirm.

## License

See [LICENSE](LICENSE). Vendor products and trademarks belong to their respective owners.
