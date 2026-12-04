// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_agt.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM agent for the axi_master UVC: driver + sequencer (when active), monitor, and coverage subscriber.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_AGT_SV
`define AXI_MASTER_AGT_SV

class axi_master_agt extends uvm_agent;

  `uvm_component_utils(axi_master_agt)

  axi_master_agt_config cfg;
  axi_master_monitor mon;
  axi_master_driver drv;
  axi_master_sequencer sqr;
  axi_master_coverage cov;

 
  function new(string name = "axi_master_agt", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // ---------------------------------------------------------------------------
  // UVM Phases
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(axi_master_agt_config)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal("NOCFG", "axi_master_agt_config not found in config_db")
    end

    is_active = cfg.is_active;
    uvm_config_db#(axi_master_agt_config)::set(this, "*", "cfg", cfg);

    mon = axi_master_monitor::type_id::create("mon", this);

    if (is_active == UVM_ACTIVE) begin
      sqr = axi_master_sequencer::type_id::create("sqr", this);
      drv = axi_master_driver::type_id::create("drv", this);
    end

    if (cfg.enable_coverage) begin
      cov = axi_master_coverage::type_id::create("cov", this);
    end
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(sqr.seq_item_export);
    end

    if (cfg.enable_coverage) begin
      mon.ap.connect(cov.analysis_export);
    end
  endfunction : connect_phase

endclass : axi_master_agt

`endif // AXI_MASTER_AGT_SV
