// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_virtual-sequencer.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Virtual sequencer holding handles to each active sub-agent sequencer.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_VIRTUAL_SEQUENCER_SV
`define AXI_VIRTUAL_SEQUENCER_SV

class axi_virtual_sequencer extends uvm_sequencer;

  // ---------------------------------------------------------------------------
  // UVM Factory Registration
  // ---------------------------------------------------------------------------
  `uvm_component_utils(axi_virtual_sequencer)

  // ---------------------------------------------------------------------------
  // Sub-Agent Sequencer Handles
  // ---------------------------------------------------------------------------
  axi_master_sequencer axi_master_sqr;
  axi_slave_sequencer axi_slave_sqr;

  // ---------------------------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------------------------
  function new(string name = "axi_virtual_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // USER_CODE_BEGIN members
  // USER_CODE_END members

endclass : axi_virtual_sequencer

`endif // AXI_VIRTUAL_SEQUENCER_SV
