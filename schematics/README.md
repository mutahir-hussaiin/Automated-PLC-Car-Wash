# Schematics Package

This folder defines drawing templates and design notes; it contains no approved electrical drawing. Create project-specific CAD sheets and keep revision-controlled PDFs/source files here after review.

Suggested sheets: `E-001` single-line power; `E-002` 24 V/12 V distribution and fusing; `E-101` safety relay/E-stop chain; `E-201` PLC I/O and terminal plan; `E-301` motor/relay outputs and suppression; `P-001` water process and valve/pump flow. Include drawing number, revision, author, reviewer, voltage, wire IDs, terminal IDs, protective earth, and component ratings.

## Wiring rules to resolve in design

- Validate Festo input commoning and 24 V PNP compatibility from the exact module manual.
- Do not power a 12 V load from 24 V. Size each rail from load current, inrush, duty, and protection coordination.
- Relay contacts must be rated for the actual DC inductive load; fit manufacturer-approved flyback/surge suppression at the coil/load.
- Keep mains and low-voltage wiring segregated, fuse branch circuits, bond exposed conductive parts, and provide service disconnects.
- E-stop devices are normally closed / monitored as required by the safety design and operate a hardwired safety function independent of the standard PLC.
- Provide overload/drive feedback and verify contactor drop-out and restart inhibition.
