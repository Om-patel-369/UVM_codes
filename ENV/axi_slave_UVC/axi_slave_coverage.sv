// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_coverage.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Functional coverage subscriber skeleton for axi_slave UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_COVERAGE_SV
`define AXI_SLAVE_COVERAGE_SV

class axi_slave_coverage extends uvm_subscriber #(axi_slave_seq_item);

  `uvm_component_utils(axi_slave_coverage)

  axi_slave_agt_config  cfg;
  axi_slave_seq_item item;

  // ---------------------------------------------------------------------------
  // Covergroups
  // ---------------------------------------------------------------------------
  covergroup axi_slave_cg;
    option.per_instance = 1;
    option.name         = "axi_slave_cg";
  endgroup : axi_slave_cg

  function new(string name = "axi_slave_coverage", uvm_component parent = null);
    super.new(name, parent);
    axi_slave_cg = new();
  endfunction : new

  // ---------------------------------------------------------------------------
  // UVM Phases & Callbacks
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    void'(uvm_config_db#(axi_slave_agt_config)::get(this, "", "cfg", cfg));
  endfunction : build_phase

  virtual function void write(axi_slave_seq_item t);
    item = t;
    axi_slave_cg.sample();
  endfunction : write

endclass : axi_slave_coverage

`endif // AXI_SLAVE_COVERAGE_SV
