// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_uvc.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM environment / top wrapper component for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_UVC_SV
`define AXI_MASTER_UVC_SV

class axi_master_uvc extends uvm_component;

  `uvm_component_utils(axi_master_uvc)

  axi_master_agt_config cfg;
  axi_master_agt agt[]; //multiple agents

  function new(string name = "axi_master_uvc", uvm_component parent = null);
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

    uvm_config_db#(axi_master_agt_config)::set(this, "agt*", "cfg", cfg);
    agt = new [cfg.num_of_mas_agents];

    foreach(agt[i])
    agt[i] = axi_master_agt::type_id::create($sformatf("mas_agt[%0d]",i), this);

  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

  endfunction : connect_phase

endclass : axi_master_uvc

`endif // AXI_MASTER_UVC_SV
