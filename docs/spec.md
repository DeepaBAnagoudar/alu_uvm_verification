# ALU_8bit — Design Specification

## Interface

| Signal   | Width | Direction | Description                  |
|----------|-------|-----------|-------------------------------|
| A        | 8-bit | input     | Operand A                     |
| B        | 8-bit | input     | Operand B                     |
| opcode   | 3-bit | input     | Selects operation              |
| result   | 8-bit | output    | Operation result                |
| zero     | 1-bit | output    | 1 if result == 0                |
| carry    | 1-bit | output    | Carry-out (ADD) / borrow (SUB), 0 otherwise |

## Opcode table

| opcode | Operation | Behavior                          |
|--------|-----------|-------------------------------------|
| 000    | ADD       | result = A + B                      |
| 001    | SUB       | result = A - B                      |
| 010    | AND       | result = A & B                      |
| 011    | OR        | result = A \| B                      |
| 100    | XOR       | result = A ^ B                      |
| 101    | NOT       | result = ~A (B ignored)             |
| 110    | SHL       | result = A << B[2:0]                |
| 111    | SHR       | result = A >> B[2:0]                |

## Flag rules
- `zero` = 1 whenever result == 0, for every operation.
- `carry` = true carry-out for ADD, borrow indicator for SUB, forced 0 for
  all logic/shift operations.

## Design style
- Fully combinational (no clock).
- 9-bit internal sums used for ADD/SUB so the carry/borrow bit is not lost.