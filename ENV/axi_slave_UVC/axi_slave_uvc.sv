// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_uvc.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM environment / top wrapper component for axi_slave UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_UVC_SV
`define AXI_SLAVE_UVC_SV

class axi_slave_uvc extends uvm_env;

  `uvm_component_utils(axi_slave_uvc)

  axi_slave_agt_config cfg;
  axi_slave_agt agt[];


  function new(string name = "axi_slave_uvc", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // ---------------------------------------------------------------------------
  // UVM Phases
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(axi_slave_agt_config)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal("NOCFG", "axi_slave_agt_config not found in config_db")
    end
    uvm_config_db#(axi_slave_agt_config)::set(this, "agt*", "cfg", cfg);

 //   ap  = new("ap", this);
  //  agt = axi_slave_agt::type_id::create("agt", this);

    agt = new [cfg.num_of_slv_agents];

    foreach(agt[i])
    agt[i] = axi_slave_agt::type_id::create($sformatf("slave_agt[%0d]",i), this);
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  endfunction : connect_phase

  // USER_CODE_BEGIN methods
  // USER_CODE_END methods

endclass : axi_slave_uvc

`endif // AXI_SLAVE_UVC_SV
