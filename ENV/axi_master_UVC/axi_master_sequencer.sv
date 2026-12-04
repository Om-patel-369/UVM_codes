// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_sequencer.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM sequencer skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_SEQUENCER_SV
`define AXI_MASTER_SEQUENCER_SV

class axi_master_sequencer extends uvm_sequencer #(axi_master_seq_item);
axi_master_agt_config cfg;

  `uvm_component_utils(axi_master_sequencer)

  function new(string name = "axi_master_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
  if (!uvm_config_db#(axi_master_agt_config)::get(this,"", "cfg", cfg))
  `uvm_fatal("MAS_SEQR", "axi_master_agt_config not found in config_db of master_seqr")
  endfunction


endclass : axi_master_sequencer

`endif // AXI_MASTER_SEQUENCER_SV
