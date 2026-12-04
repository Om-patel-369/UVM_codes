// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_sb.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Top environment class encapsulating sub-UVCs, virtual sequencer, ref-model, and scoreboard.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_sb_SV
`define AXI_sb_SV

class axi_sb extends uvm_scoreboard;
  `uvm_component_utils(axi_sb)

  uvm_analysis_imp#(axi_slave_seq_item,axi_sb) a_imp;
  axi_slave_seq_item txn_q [$];
  axi_env_config cfg;
  

  function new(string name = "axi_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

   // UVM Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(axi_env_config)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal("NOCFG", "axi_env_config not found in config_db")
    end

    a_imp = new("mon to sb analysis import",this);

  endfunction : build_phase

  // UVM Connect Phase
   virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);


  endfunction : connect_phase

  function void write(axi_slave_seq_item tx);
   txn_q.push_back(tx);
   `uvm_info("SB","--------------- SB GOT TXN FROM SLAVE MONITOR ---------------",UVM_LOW)
  endfunction


    // UVM run Phase
   task run_phase(uvm_phase phase);
    super.run_phase(phase);

    endtask

endclass



`endif //
