# Opcode Table

Instruction format: 8 bits = [7:4] opcode, [3:0] operand

| Opcode (bin) | Hex | Mnemonic | Operand | Operation                          |
|--------------|-----|----------|---------|------------------------------------|
| 0000         | 0x0 | NOP      | —       | Do nothing                         |
| 0001         | 0x1 | LDA      | addr    | A ← mem[addr]                      |
| 0010         | 0x2 | LDI      | n       | A ← n                              |
| 0011         | 0x3 | —        | —       | Unused                             |
| 0100         | 0x4 | ADD      | addr    | A ← A + mem[addr], update C and Z  |
| 0101         | 0x5 | SUB      | addr    | A ← A − mem[addr], update C and Z  |
| 0110         | 0x6 | —        | —       | Unused                             |
| 0111         | 0x7 | —        | —       | Unused                             |
| 1000         | 0x8 | STA      | addr    | mem[addr] ← A                      |
| 1001         | 0x9 | —        | —       | Unused                             |
| 1010         | 0xA | JMP      | addr    | PC ← addr                          |
| 1011         | 0xB | JC       | addr    | If C = 1: PC ← addr                |
| 1100         | 0xC | JZ       | addr    | If Z = 1: PC ← addr                |
| 1101         | 0xD | —        | —       | Unused                             |
| 1110         | 0xE | OUT      | —       | OUT ← A (show A on the display)    |
| 1111         | 0xF | HLT      | —       | Stop the clock                     |

## Registers
- **A**: accumulator, the main working register
- **B**: holds the second number for ADD/SUB (loaded from memory)
- **OUT**: output register, drives the display
- **PC**: program counter, address of the next instruction
- **IR**: instruction register, holds the current instruction

## Flags
- **C (carry)**: 1 if the last ADD/SUB carried out of bit 7
- **Z (zero)**: 1 if the last ADD/SUB result was 0