// Code your testbench here
// or browse Examples
`timescale 1ns/1ps

module alu_8bit_tb;

    reg  [7:0] A, B;
    reg  [2:0] opcode;
    wire [7:0] result;
    wire       zero;
    wire       carry;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    reg [7:0] exp_result;
    reg       exp_zero;
    reg       exp_carry;

    alu_8bit dut (
        .A      (A),
        .B      (B),
        .opcode (opcode),
        .result (result),
        .zero   (zero),
        .carry  (carry)
    );

    task ref_model(input [7:0] a, input [7:0] b, input [2:0] op,
                   output [7:0] exp_res, output exp_z, output exp_c);
        reg [8:0] add_ext, sub_ext;
        begin
            add_ext = {1'b0, a} + {1'b0, b};
            sub_ext = {1'b0, a} - {1'b0, b};
            exp_c = 1'b0;
            case (op)
                3'b000: begin exp_res = add_ext[7:0]; exp_c = add_ext[8]; end
                3'b001: begin exp_res = sub_ext[7:0]; exp_c = sub_ext[8]; end
                3'b010: exp_res = a & b;
                3'b011: exp_res = a | b;
                3'b100: exp_res = a ^ b;
                3'b101: exp_res = ~a;
                3'b110: exp_res = a << b[2:0];
                3'b111: exp_res = a >> b[2:0];
                default: exp_res = 8'b0;
            endcase
            exp_z = (exp_res == 8'b0);
        end
    endtask

    always @(*) begin
        a_carry_only_for_addsub: assert (opcode == 3'b000 || opcode == 3'b001 || carry == 1'b0)
            else $error("ASSERTION FAIL: carry=1 for non-arithmetic opcode %b", opcode);

        a_zero_flag_correct: assert (zero == (result == 8'b0))
            else $error("ASSERTION FAIL: zero flag mismatch, result=%0d zero=%b", result, zero);

        a_no_unknown_result: assert (!$isunknown(result))
            else $error("ASSERTION FAIL: result contains unknown bits");
    end

    covergroup cg_alu;
        cp_opcode: coverpoint opcode {
            bins add_op = {3'b000};
            bins sub_op = {3'b001};
            bins and_op = {3'b010};
            bins or_op  = {3'b011};
            bins xor_op = {3'b100};
            bins not_op = {3'b101};
            bins shl_op = {3'b110};
            bins shr_op = {3'b111};
        }
        cp_zero: coverpoint zero {
            bins zero_low  = {0};
            bins zero_high = {1};
        }
        cp_carry: coverpoint carry {
            bins carry_low  = {0};
            bins carry_high = {1};
        }
        cp_a_boundary: coverpoint A {
            bins min_val = {8'h00};
            bins max_val = {8'hFF};
            bins others  = default;
        }
        cp_b_boundary: coverpoint B {
            bins min_val = {8'h00};
            bins max_val = {8'hFF};
            bins others  = default;
        }
        cross_opcode_zero: cross cp_opcode, cp_zero;
    endgroup

    cg_alu cg = new();

    task check_result(input [8*24:1] test_name);
        begin
            #1;
            ref_model(A, B, opcode, exp_result, exp_zero, exp_carry);
            cg.sample();
            if (result === exp_result && zero === exp_zero && carry === exp_carry) begin
                pass_count = pass_count + 1;
                $display("PASS: %s | A=%0d B=%0d opcode=%b -> result=%0d zero=%0d carry=%0d",
                          test_name, A, B, opcode, result, zero, carry);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %s | A=%0d B=%0d opcode=%b -> got result=%0d zero=%0d carry=%0d | expected result=%0d zero=%0d carry=%0d",
                          test_name, A, B, opcode, result, zero, carry, exp_result, exp_zero, exp_carry);
            end
        end
    endtask

    initial begin
        $display("=== ALU_8bit Testbench Start ===");

        A = 10;  B = 20;  opcode = 3'b000; check_result("T01_ADD_basic");
        A = 255; B = 1;   opcode = 3'b000; check_result("T02_ADD_overflow");
        A = 20;  B = 10;  opcode = 3'b001; check_result("T03_SUB_basic");
        A = 5;   B = 10;  opcode = 3'b001; check_result("T04_SUB_borrow");
        A = 8'hF0; B = 8'h0F; opcode = 3'b010; check_result("T05_AND");
        A = 8'hF0; B = 8'h0F; opcode = 3'b011; check_result("T06_OR");
        A = 8'hAA; B = 8'hAA; opcode = 3'b100; check_result("T07_XOR_identical");
        A = 8'h0F; B = 8'h00; opcode = 3'b101; check_result("T08_NOT");
        A = 8'h0F; B = 8'h00; opcode = 3'b110; check_result("T09_SHL_0");
        A = 8'h01; B = 8'h07; opcode = 3'b110; check_result("T10_SHL_7");
        A = 8'h80; B = 8'h07; opcode = 3'b111; check_result("T11_SHR_7");
        A = 8'h00; B = 8'hFF; opcode = 3'b010; check_result("T12_zero_flag_AND");
      A = 50;    B = 50;    opcode = 3'b001; check_result("T14_SUB_zero");
        A = 0;     B = 0;     opcode = 3'b011; check_result("T15_OR_zero");
        A = 8'hFF; B = 8'h00; opcode = 3'b101; check_result("T16_NOT_zero");
        A = 8'h80; B = 8'h01; opcode = 3'b110; check_result("T17_SHL_zero");
        A = 8'h01; B = 8'h01; opcode = 3'b111; check_result("T18_SHR_zero");
        A = 8'hFF; B = 8'hFF; opcode = 3'b010; check_result("T19_AND_nonzero");
        A = 8'hF0; B = 8'h0F; opcode = 3'b100; check_result("T20_XOR_nonzero");

        for (i = 0; i < 50; i = i + 1) begin
            A = $random;
            B = $random;
            opcode = $random;
            check_result("T13_random");
        end

        $display("=== ALU_8bit Testbench Complete ===");
        $display("PASS = %0d, FAIL = %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("*** ALL TESTS PASSED ***");
        else
            $display("*** %0d TEST(S) FAILED ***", fail_count);

        $display("---- Functional Coverage Breakdown ----");
        $display("Overall coverage    = %0.2f %%", cg.get_coverage());
        $display("Opcode coverage     = %0.2f %%", cg.cp_opcode.get_coverage());
        $display("Zero flag coverage  = %0.2f %%", cg.cp_zero.get_coverage());
        $display("Carry flag coverage = %0.2f %%", cg.cp_carry.get_coverage());
        $display("A boundary coverage = %0.2f %%", cg.cp_a_boundary.get_coverage());
        $display("B boundary coverage = %0.2f %%", cg.cp_b_boundary.get_coverage());
        $display("Cross opcode/zero   = %0.2f %%", cg.cross_opcode_zero.get_coverage());

        $finish;
    end

endmodule