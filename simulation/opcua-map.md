# OPC UA Namespace Template

Use a server/client configuration supported by the exact Festo runtime and digital-twin versions. Security policy, certificates, user roles, endpoint, and namespace index are deployment-specific and intentionally not guessed here.

| Node ID placeholder | Type | Access | Meaning |
|---|---|---|---|
| `ns=<N>;s=Wash.Mode` | UInt16 | read | 0 offline, 1 HIL test, 2 physical read-only |
| `ns=<N>;s=Wash.StepCode` | UInt16 | read | Current state enum |
| `ns=<N>;s=Wash.FaultCode` | UInt16 | read | Latched fault cause |
| `ns=<N>;s=Wash.Heartbeat` | UInt32 | read | Monotonic communication health counter |
| `ns=<N>;s=Wash.Inputs.Entry` | Boolean | read/test write | Write only in isolated, validated HIL mode |
| `ns=<N>;s=Wash.Inputs.SumpLow` | Boolean | read/test write | Test input; physical mode uses actual sensor |
| `ns=<N>;s=Wash.Outputs.Conveyor` | Boolean | read-only | PLC commanded output image; never twin-authoritative |
| `ns=<N>;s=Water.SumpHigh` | Boolean | read | High level and overflow inhibit status |

Configure certificate trust, encryption/signing, least-privilege roles, endpoint allowlists, timeouts, and behavior on disconnect. Reject stale writes and require a PLC-owned mode interlock. Do not expose output write nodes to the twin.
