# Mini SRAM Controller with BIST and Fault Injection

A Verilog RTL course project implementing a 16 × 8-bit behavioral SRAM controller, a five-state FSM, built-in self-test (BIST), and controlled fault injection.

## Features

- Normal synchronous read/write operations.
- BIST writes hexadecimal A0–AF to addresses 0–15, then reads and compares each word.
- Fault injection replaces A5 with 00 at address 5 when enabled.
- `done` indicates completion; `pass` is meaningful as a BIST result at completion.

## Files

- `RTL/DFC.v`: controller and behavioral memory.
- `Testbench/PATTERN.v`: stimulus and result checks.
- `Testbench/TESTBED.v`: top-level simulation and waveform dump.

## FSM

Normal: IDLE → NORMAL → DONE_STATE → IDLE

BIST: IDLE → BIST_WRITE → BIST_READ → DONE_STATE → IDLE

## Simulation

With Icarus Verilog:

```sh
iverilog -g2012 -s TESTBED -o simv RTL/DFC.v Testbench/PATTERN.v Testbench/TESTBED.v
vvp simv
```

For a simulator configured with FSDB support, define `FSDB` (e.g. VCS `+define+FSDB`) to generate an FSDB instead of VCD.

Expected results:

| Test | Expected |
|---|---|
| Normal write/read at address 3 | dout = 55 (hex) |
| BIST without fault | pass = 1 |
| BIST with fault | pass = 0 (fault detected) |

## Limitations

This is a behavioral RTL memory model, not a transistor-level SRAM implementation. BIST overwrites existing data, uses one address-dependent pattern, and does not guarantee coverage of all memory faults. Fault injection models an incorrect write, not a physical defect. Keep inputs stable until the requested operation completes.
