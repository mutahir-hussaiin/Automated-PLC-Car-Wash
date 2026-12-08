"""Local Modbus TCP register image for offline HIL integration experiments.

Not a PLC, safety controller, or production gateway. Defaults to loopback and
non-privileged port 1502. No actual actuator outputs are connected.
"""
from __future__ import annotations

import argparse
import asyncio

from pymodbus.datastore import ModbusSequentialDataBlock, ModbusServerContext, ModbusSlaveContext
from pymodbus.server import StartAsyncTcpServer


def build_context() -> ModbusServerContext:
    # Coils 0..15, discrete inputs 0..15, holding/input registers 0..15.
    slave = ModbusSlaveContext(
        co=ModbusSequentialDataBlock(0, [0] * 16),
        di=ModbusSequentialDataBlock(0, [0] * 16),
        hr=ModbusSequentialDataBlock(0, [0] * 16),
        ir=ModbusSequentialDataBlock(0, [0] * 16),
        zero_mode=True,
    )
    return ModbusServerContext(slaves=slave, single=True)


async def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default="127.0.0.1", help="Bind interface (default: loopback)")
    parser.add_argument("--port", type=int, default=1502)
    args = parser.parse_args()
    context = build_context()
    print(f"Mock Modbus TCP listening on {args.host}:{args.port}; no physical I/O attached")
    await StartAsyncTcpServer(context=context, address=(args.host, args.port))


if __name__ == "__main__":
    asyncio.run(main())
