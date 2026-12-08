# Simulation and HIL Bridge

`mock_modbus_server.py` exposes a local Modbus TCP holding/input register image for offline integration. It is a protocol demonstration only: it does not model real PLC execution, safety, or fluid dynamics. The main README contains startup steps.

## Map convention

Register offsets are zero-based in the Python API and described in [`modbus_map.json`](modbus_map.json). Confirm whether your client GUI labels addresses zero-based or one-based. Values are 16-bit unsigned; booleans use 0/1. Do not let a twin write physical outputs directly. Prefer read-only status and a dedicated, explicitly enabled test-input block with PLC-side validation.

| Area | Offset | Direction | Signal |
|---|---:|---|---|
| Coils | 0–15 | twin→mock/test input | start, stop, entry, zones, exit, floats, overloads, safety feedback |
| Discrete inputs | 0–15 | mock→client | output image and fault status |
| Holding registers | 0–15 | client↔mock | mode, step, fault, heartbeat, counters (template) |

For OPC UA use [`opcua-map.md`](opcua-map.md). Keep Modbus TCP on an isolated test LAN/VPN; protocol security depends on device/version and network controls.
