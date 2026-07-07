# ALU_8bit — Verification / Test Plan

## Objective
Verify that the ALU produces functionally correct results and status
flags for all 8 opcodes, across normal and boundary-condition inputs.

## Features to be verified
1. Correct result for each of the 8 operations
2. Correct zero flag under all operations
3. Correct carry flag for ADD, correct borrow behavior for SUB
4. Correct behavior for undefined/edge shift amounts
5. NOT operation correctly ignores B

## Test scenarios

| ID   | Description                        | A     | B     | opcode | Expected result | Expected zero | Expected carry |
|------|-------------------------------------|-------|-------|--------|------------------|----------------|------------------|
| T01  | Simple add, no overflow             | 10    | 20    | ADD    | 30               | 0              | 0                |
| T02  | Add causing overflow (carry-out)    | 255   | 1     | ADD    | 0                | 1              | 1                |
| T03  | Simple sub, no borrow               | 20    | 10    | SUB    | 10               | 0              | 0                |
| T04  | Sub causing borrow (A < B)          | 5     | 10    | SUB    | 251              | 0              | 1                |
| T05  | AND basic case                      | 0xF0  | 0x0F  | AND    | 0x00             | 1              | 0                |
| T06  | OR basic case                       | 0xF0  | 0x0F  | OR     | 0xFF             | 0              | 0                |
| T07  | XOR identical operands              | 0xAA  | 0xAA  | XOR    | 0x00             | 1              | 0                |
| T08  | NOT operation                       | 0x0F  | -     | NOT    | 0xF0             | 0              | 0                |
| T09  | Shift left by 0 (no change)         | 0x0F  | 0     | SHL    | 0x0F             | 0              | 0                |
| T10  | Shift left by 7 (max)               | 0x01  | 7     | SHL    | 0x80             | 0              | 0                |
| T11  | Shift right by 7 (max)              | 0x80  | 7     | SHR    | 0x01             | 0              | 0                |
| T12  | Zero flag check on AND              | 0x00  | 0xFF  | AND    | 0x00             | 1              | 0                |
| T14  | SUB forced to zero                  | 50    | 50    | SUB    | 0                | 1              | 0                |
| T15  | OR forced to zero                   | 0     | 0     | OR     | 0                | 1              | 0                |
| T16  | NOT forced to zero                  | 0xFF  | -     | NOT    | 0                | 1              | 0                |
| T17  | SHL forced to zero                  | 0x80  | 1     | SHL    | 0                | 1              | 0                |
| T18  | SHR forced to zero                  | 0x01  | 1     | SHR    | 0                | 1              | 0                |
| T19  | AND forced non-zero                 | 0xFF  | 0xFF  | AND    | 0xFF             | 0              | 0                |
| T20  | XOR forced non-zero                 | 0xF0  | 0x0F  | XOR    | 0xFF             | 0              | 0                |
| T13  | Randomized regression (x50)         | rand  | rand  | rand   | model-checked    | model-checked  | model-checked    |

## Coverage goals
- All 8 opcode values exercised at least once
- Zero flag exercised as both 0 and 1
- Carry/borrow exercised as both 0 and 1
- Boundary values (0x00, 0xFF) used as both A and B
- Every opcode exercised with both a zero and non-zero result (cross-coverage)

## Pass/fail criteria
A test passes if DUT output (result, zero, carry) matches the expected
value computed by a reference model in the testbench, for every
scenario above, with zero mismatches across the randomized regression.

## Verification Results

- Directed + randomized tests: 19 directed, 50 randomized — 69 total, all PASS (0 failures)
- SVA assertions: 0 violations across full run
  - Carry only asserted for ADD/SUB opcodes
  - Zero flag always matches (result == 0)
  - No unknown/X bits in result
- Functional coverage: 100% across all coverpoints
  - Opcode coverage: 100%
  - Zero flag coverage: 100%
  - Carry flag coverage: 100%
  - A boundary coverage: 100%
  - B boundary coverage: 100%
  - Cross opcode x zero coverage: 100%
- Simulators used: ModelSim Intel FPGA Edition 2020.1 (directed testbench),
  Aldec Riviera-PRO via EDA Playground (SVA + functional coverage, due to
  ModelSim FPGA Edition licensing restrictions on covergroup)

## UVM Verification Results (Phase 2)

A full UVM testbench was built for the same DUT (alu_8bit), reusing the
verification intent from the original test plan but restructured into
a reusable class-based environment.

- Components: alu_if, alu_transaction, alu_sequence, alu_driver,
  alu_monitor, alu_scoreboard, alu_agent, alu_env, alu_test, alu_tb_top
- Test results: 69/69 transactions PASS, 0 FAIL
- UVM Report Summary: 0 UVM_ERROR, 0 UVM_FATAL
- Functional coverage: 100% (opcode, zero, carry, A/B boundary,
  cross opcode x zero)
- Simulator: Aldec Riviera-PRO 2025.04 via EDA Playground (UVM 1.2)

This demonstrates the same DUT verified through two escalating
methodologies: a self-checking directed/random testbench with SVA and
coverage, followed by a full constrained-random UVM environment.
