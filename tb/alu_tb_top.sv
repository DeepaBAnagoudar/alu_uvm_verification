`include "uvm_macros.svh"
import uvm_pkg::*;

module alu_tb_top;

    alu_if vif();

    alu_8bit dut (
        .A      (vif.A),
        .B      (vif.B),
        .opcode (vif.opcode),
        .result (vif.result),
        .zero   (vif.zero),
        .carry  (vif.carry)
    );

    initial begin
        uvm_config_db#(virtual alu_if)::set(null, "*", "vif", vif);
        run_test("alu_test");
    end

endmodule