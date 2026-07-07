`include "uvm_macros.svh"
import uvm_pkg::*;
`uvm_analysis_imp_decl(_alu)

class alu_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(alu_scoreboard)

    uvm_analysis_imp_alu #(alu_transaction, alu_scoreboard) item_collected_export;

    int pass_count = 0;
    int fail_count = 0;

    function new(string name = "alu_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        item_collected_export = new("item_collected_export", this);
    endfunction

    function void write_alu(alu_transaction tr);
        bit [7:0] exp_result;
        bit       exp_zero;
        bit       exp_carry;
        bit [8:0] add_ext, sub_ext;

        add_ext = {1'b0, tr.A} + {1'b0, tr.B};
        sub_ext = {1'b0, tr.A} - {1'b0, tr.B};
        exp_carry = 1'b0;

        case (tr.opcode)
            3'b000: begin exp_result = add_ext[7:0]; exp_carry = add_ext[8]; end
            3'b001: begin exp_result = sub_ext[7:0]; exp_carry = sub_ext[8]; end
            3'b010: exp_result = tr.A & tr.B;
            3'b011: exp_result = tr.A | tr.B;
            3'b100: exp_result = tr.A ^ tr.B;
            3'b101: exp_result = ~tr.A;
            3'b110: exp_result = tr.A << tr.B[2:0];
            3'b111: exp_result = tr.A >> tr.B[2:0];
            default: exp_result = 8'b0;
        endcase
        exp_zero = (exp_result == 8'b0);

        if (tr.result === exp_result && tr.zero === exp_zero && tr.carry === exp_carry) begin
            pass_count++;
            `uvm_info("SCB", $sformatf("PASS | A=%0d B=%0d opcode=%b -> result=%0d zero=%0d carry=%0d",
                       tr.A, tr.B, tr.opcode, tr.result, tr.zero, tr.carry), UVM_LOW)
        end else begin
            fail_count++;
            `uvm_error("SCB", $sformatf("FAIL | A=%0d B=%0d opcode=%b -> got result=%0d zero=%0d carry=%0d | expected result=%0d zero=%0d carry=%0d",
                       tr.A, tr.B, tr.opcode, tr.result, tr.zero, tr.carry, exp_result, exp_zero, exp_carry))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SCB", $sformatf("=== Scoreboard Summary: PASS=%0d FAIL=%0d ===", pass_count, fail_count), UVM_LOW)
    endfunction

endclass