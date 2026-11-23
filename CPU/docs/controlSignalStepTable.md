# Control Signals

The control unit drives these signals. Each one connects to an input on an existing module.
All signals are 0 (off) unless listed as on in a step.

| Signal       | Width | Goes to                | When on (1)                                  |
|--------------|-------|------------------------|----------------------------------------------|
| `pc_incr`    | 1     | PC `incr`              | PC moves to the next instruction             |
| `pc_jump`    | 1     | PC `jump`              | PC loads the IR operand (jump target)        |
| `ir_load`    | 1     | IR `load`              | IR grabs the instruction from memory         |
| `addr_sel`   | 1     | Memory address mux     | 0 = address from PC, 1 = address from IR operand |
| `mem_we`     | 1     | Memory `we`            | Write A into memory                          |
| `a_load`     | 1     | A register `load`      | A captures new data (source picked by `a_src`) |
| `a_src`      | 2     | Mux in front of A      | 00 = memory, 01 = ALU result, 10 = IR operand |
| `b_load`     | 1     | B register `load`      | B captures data from memory                  |
| `alu_sub`    | 1     | ALU `sub`              | ALU subtracts instead of adds                |
| `flags_load` | 1     | C and Z flag registers | Save carry and zero from the ALU             |
| `out_load`   | 1     | OUT register `load`    | Copy A to the display                        |
| `halt`       | 1     | Clock enable           | Stop the CPU                                 |

# Step Table

Each instruction runs as a series of steps (one per clock tick).
T0 is fetch and is the same for every instruction.
After an instruction's last step, the step counter goes back to T0.

| Instr | T0 (fetch)                              | T1                         | T2 | T3 |
|-------|-----------------------------------------|----------------------------|----|----|
| NOP   | `addr_sel`=PC, `ir_load`, `pc_incr`     |                            |    |    |
| LDA   | `addr_sel`=PC, `ir_load`, `pc_incr`     | `a_src`=operand, `a_load`  |    |    |
| LDI   | `addr_sel`=PC, `ir_load`, `pc_incr`     | `a_src`=operand, `a_load`  |    |    |
| ADD   | `addr_sel`=PC, `ir_load`, `pc_incr`     | `a_src`=operand, `a_load`  | `b_load`,    |    |
| SUB   | `addr_sel`=PC, `ir_load`, `pc_incr`     |                            |    |    |
| STA   | `addr_sel`=PC, `ir_load`, `pc_incr`     | `mem_we`=operand, `addr_sel`=operand                   |    |    |
| JMP   | `addr_sel`=PC, `ir_load`, `pc_incr`     |                            |    |    |
| JC    | `addr_sel`=PC, `ir_load`, `pc_incr`     |                            |    |    |
| JZ    | `addr_sel`=PC, `ir_load`, `pc_incr`     |                            |    |    |
| OUT   | `addr_sel`=PC, `ir_load`, `pc_incr`     | `out_load`                 |    |    |
| HLT   | `addr_sel`=PC, `ir_load`, `pc_incr`     | `halt`                     |    |    |