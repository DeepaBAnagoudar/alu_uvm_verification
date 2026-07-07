`include "uvm_macros.svh"
import uvm_pkg::*;
class alu_transaction extends uvm_sequence_item;

    rand bit [7:0] A;
    rand bit [2:0] opcode;
    rand bit [7:0] B;

    bit [7:0] result;
    bit       zero;
    bit       carry;

    `uvm_object_utils_begin(alu_transaction)
        `uvm_field_int(A,      UVM_ALL_ON)
        `uvm_field_int(B,      UVM_ALL_ON)
        `uvm_field_int(opcode, UVM_ALL_ON)
        `uvm_field_int(result, UVM_ALL_ON)
        `uvm_field_int(zero,   UVM_ALL_ON)
        `uvm_field_int(carry,  UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "alu_transaction");
        super.new(name);
    endfunction

    constraint c_boundary_bias {
        A dist { 8'h00 := 1, 8'hFF := 1, [8'h01:8'hFE] := 8 };
        B dist { 8'h00 := 1, 8'hFF := 1, [8'h01:8'hFE] := 8 };
    }

endclass