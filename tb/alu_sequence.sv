`include "uvm_macros.svh"
import uvm_pkg::*;
class alu_sequence extends uvm_sequence #(alu_transaction);

    `uvm_object_utils(alu_sequence)

    function new(string name = "alu_sequence");
        super.new(name);
    endfunction

    task body();
        alu_transaction tr;

        // Directed tests (same intent as T01-T20 from your old testbench)
        drive_one(8'd10,  8'd20,  3'b000); // ADD basic
        drive_one(8'd255, 8'd1,   3'b000); // ADD overflow
        drive_one(8'd20,  8'd10,  3'b001); // SUB basic
        drive_one(8'd5,   8'd10,  3'b001); // SUB borrow
        drive_one(8'hF0,  8'h0F,  3'b010); // AND
        drive_one(8'hF0,  8'h0F,  3'b011); // OR
        drive_one(8'hAA,  8'hAA,  3'b100); // XOR identical
        drive_one(8'h0F,  8'h00,  3'b101); // NOT
        drive_one(8'h0F,  8'h00,  3'b110); // SHL by 0
        drive_one(8'h01,  8'h07,  3'b110); // SHL by 7
        drive_one(8'h80,  8'h07,  3'b111); // SHR by 7
        drive_one(8'h00,  8'hFF,  3'b010); // zero flag AND
        drive_one(50,      50,      3'b001); // SUB -> zero
        drive_one(0,       0,       3'b011); // OR -> zero
        drive_one(8'hFF,   8'h00,   3'b101); // NOT -> zero
        drive_one(8'h80,   8'h01,   3'b110); // SHL -> zero
        drive_one(8'h01,   8'h01,   3'b111); // SHR -> zero
        drive_one(8'hFF,   8'hFF,   3'b010); // AND -> nonzero
        drive_one(8'hF0,   8'h0F,   3'b100); // XOR -> nonzero
        // Randomized transactions (constraint-driven, replaces your old $random loop)
        repeat (50) begin
            tr = alu_transaction::type_id::create("tr");
            start_item(tr);
            if (!tr.randomize())
                `uvm_error("SEQ", "Randomization failed")
            finish_item(tr);
        end
    endtask

    task drive_one(bit [7:0] a, bit [7:0] b, bit [2:0] op);
        alu_transaction tr;
        tr = alu_transaction::type_id::create("tr");
        start_item(tr);
        tr.A = a;
        tr.B = b;
        tr.opcode = op;
        finish_item(tr);
    endtask

endclass