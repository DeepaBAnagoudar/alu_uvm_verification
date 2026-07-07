`include "uvm_macros.svh"
import uvm_pkg::*;
class alu_coverage extends uvm_subscriber #(alu_transaction);

    `uvm_component_utils(alu_coverage)

    bit [2:0] cov_opcode;
    bit       cov_zero;
    bit       cov_carry;
    bit [7:0] cov_a;
    bit [7:0] cov_b;

    covergroup cg_alu;
        cp_opcode: coverpoint cov_opcode {
            bins add_op = {3'b000};
            bins sub_op = {3'b001};
            bins and_op = {3'b010};
            bins or_op  = {3'b011};
            bins xor_op = {3'b100};
            bins not_op = {3'b101};
            bins shl_op = {3'b110};
            bins shr_op = {3'b111};
        }
        cp_zero: coverpoint cov_zero {
            bins zero_low  = {0};
            bins zero_high = {1};
        }
        cp_carry: coverpoint cov_carry {
            bins carry_low  = {0};
            bins carry_high = {1};
        }
        cp_a_boundary: coverpoint cov_a {
            bins min_val = {8'h00};
            bins max_val = {8'hFF};
            bins others  = default;
        }
        cp_b_boundary: coverpoint cov_b {
            bins min_val = {8'h00};
            bins max_val = {8'hFF};
            bins others  = default;
        }
        cross_opcode_zero: cross cp_opcode, cp_zero;
    endgroup

    function new(string name = "alu_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_alu = new();
    endfunction

    function void write(alu_transaction t);
        cov_opcode = t.opcode;
        cov_zero   = t.zero;
        cov_carry  = t.carry;
        cov_a      = t.A;
        cov_b      = t.B;
        cg_alu.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf("Overall functional coverage = %0.2f %%", cg_alu.get_coverage()), UVM_LOW)
    endfunction

endclass