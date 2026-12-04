// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_coverage.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Functional coverage subscriber skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_COVERAGE_SV
`define AXI_MASTER_COVERAGE_SV

class axi_master_coverage extends uvm_subscriber #(axi_master_seq_item);

  `uvm_component_utils(axi_master_coverage)

  axi_master_agt_config  cfg;
  axi_master_seq_item item;

  // ---------------------------------------------------------------------------
  // Covergroups
  // ---------------------------------------------------------------------------
  covergroup axi_master_cg;
    option.per_instance = 1;
    option.name         = "axi_master_cg";

  //add coverpoints
  endgroup : axi_master_cg

  // ---------------------------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------------------------
  function new(string name = "axi_master_coverage", uvm_component parent = null);
    super.new(name, parent);
    axi_master_cg = new();
  endfunction : new

  // ---------------------------------------------------------------------------
  // UVM Phases/Methods
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    void'(uvm_config_db#(axi_master_agt_config)::get(this, "", "cfg", cfg));
  endfunction : build_phase

  virtual function void write(axi_master_seq_item t);
    item = t;
    axi_master_cg.sample();
  endfunction : write

endclass : axi_master_coverage

`endif // AXI_MASTER_COVERAGE_SV
