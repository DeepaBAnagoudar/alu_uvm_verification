`include "uvm_macros.svh"
import uvm_pkg::*;
class alu_driver extends uvm_driver #(alu_transaction);

    `uvm_component_utils(alu_driver)

    virtual alu_if vif;

    function new(string name = "alu_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Virtual interface not set for alu_driver")
    endfunction

    task run_phase(uvm_phase phase);
        alu_transaction tr;
        forever begin
            seq_item_port.get_next_item(tr);

            vif.A      = tr.A;
            vif.B      = tr.B;
            vif.opcode = tr.opcode;

            #1; // allow combinational logic to settle before releasing the item

            seq_item_port.item_done();
        end
    endtask

endclass