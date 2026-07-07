`include "uvm_macros.svh"
import uvm_pkg::*;
class alu_monitor extends uvm_monitor;

    `uvm_component_utils(alu_monitor)

    virtual alu_if vif;
    uvm_analysis_port #(alu_transaction) ap;

    function new(string name = "alu_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Virtual interface not set for alu_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        alu_transaction tr;
        forever begin
            #1; // wait for the driver's assignment + combinational settling
            tr = alu_transaction::type_id::create("tr");
            tr.A      = vif.A;
            tr.B      = vif.B;
            tr.opcode = vif.opcode;
            tr.result = vif.result;
            tr.zero   = vif.zero;
            tr.carry  = vif.carry;
            ap.write(tr);
        end
    endtask

endclass