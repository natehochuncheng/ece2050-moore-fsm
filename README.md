# ECE2050 Moore Finite State Machine

The snail smiles for one clock cycle when two consecutive samples of `Crawled` are `0` followed by `1`. The controller samples on the rising edge of `CLK`. An active-high asynchronous `Reset` sets the state to S0.

| State | Encoding | `Smile` | Next if `Crawled = 0` | Next if `Crawled = 1` |
| --- | --- | --- | --- | --- |
| S0 | `00` | `0` | S1 | S0 |
| S1 | `01` | `0` | S1 | S2 |
| S2 | `10` | `1` | S1 | S0 |

The unused state code `11` returns to S0 on the next rising edge.

## Course submission

- [Design source](snail_fsm.vhd)
- [Testbench](tb_snail_fsm.vhd)
- [Vivado 2016.1 behavioral simulation screenshot](behavioral_simulation.png)

## Reproduce in Vivado

1. Add `snail_fsm.vhd` as a design source and `tb_snail_fsm.vhd` as a simulation source. Set `tb_snail_fsm` as the simulation top.
2. Select **Run Simulation > Run Behavioral Simulation**, then **Run All**. Select **Zoom Fit** to show the full 0–50 s time range.
3. Inspect `CLK`, `Reset`, `Crawled`, and `Smile`. The screenshot also shows the two state bits in binary.

The clock period is 5 s. `Crawled` is high from 2.5 to 17.5 s. The reset pulse runs from approximately 3.30 to 5.75 s, estimated from the handout's time grid. `Smile` is uninitialized before reset and stays at `0` after reset because these inputs contain no sampled `01` after reset.

Vivado 2016.1 completed the 50 s behavioral run and synthesized the design to two FDCE flip-flops. A separate verification run exercised all six state transitions and reset while smiling.
