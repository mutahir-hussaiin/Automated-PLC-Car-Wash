# PLC Logic

`wash_controller.st` is a vendor-neutral Structured Text reference for translating to Festo CODESYS Ladder Diagram. It models wash sequencing and basic water permissives; it is not a safety PLC program. The rung intent is documented in [`ladder-logic.md`](ladder-logic.md).

Before use: assign real I/O, implement the project in CODESYS, confirm TON/edge semantics for the target, add hardware-specific motor protection feedback, review failure modes, and test with outputs inhibited. Standard PLC logic cannot replace a safety relay or certified safety function.
