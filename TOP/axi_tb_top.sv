// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_tb_top.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Testbench top: clocks, resets, interfaces, DUT and config_db hand-off. Test is chosen with +UVM_TESTNAME.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
module axi_tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  `include "axi_defines.sv"
  import axi_enum_pkg::*;
  import axi_test_pkg::*;

  //clk
  localparam real ACLK_PERIOD_NS = 10;
  bit aclk = 1'b0;
  always #(ACLK_PERIOD_NS / 2.0) aclk = ~aclk;

  //reset 
  logic areset_n = 1'b0;
  initial begin
    #25;
    areset_n = 1'b1;
  end

  // Verification Interfaces

   parameter int unsigned num_of_agt = 1;

  axi_master_if axi_master_intf [num_of_agt](.aclk(aclk), .areset_n(areset_n));
  axi_slave_if axi_slave_intf [num_of_agt](.aclk(aclk), .areset_n(areset_n));

 //multiple connections as per agents 


  generate
    for (genvar i = 0; i < num_of_agt; i++) begin

// Master-to-slave signals
  assign axi_slave_intf[i].awvalid = axi_master_intf[i].awvalid;
  assign axi_slave_intf[i].awid    = axi_master_intf[i].awid;
  assign axi_slave_intf[i].awaddr  = axi_master_intf[i].awaddr;
  assign axi_slave_intf[i].awlen   = axi_master_intf[i].awlen;
  assign axi_slave_intf[i].awsize  = axi_master_intf[i].awsize;
  assign axi_slave_intf[i].awburst = axi_master_intf[i].awburst;

  assign axi_slave_intf[i].wvalid = axi_master_intf[i].wvalid;
  assign axi_slave_intf[i].wid    = axi_master_intf[i].wid;
  assign axi_slave_intf[i].wdata  = axi_master_intf[i].wdata;
  assign axi_slave_intf[i].wstrb  = axi_master_intf[i].wstrb;
  assign axi_slave_intf[i].wlast  = axi_master_intf[i].wlast;
  assign axi_slave_intf[i].bready = axi_master_intf[i].bready;

  assign axi_slave_intf[i].arvalid = axi_master_intf[i].arvalid;
  assign axi_slave_intf[i].arid    = axi_master_intf[i].arid;
  assign axi_slave_intf[i].araddr  = axi_master_intf[i].araddr;
  assign axi_slave_intf[i].arlen   = axi_master_intf[i].arlen;
  assign axi_slave_intf[i].arsize  = axi_master_intf[i].arsize;
  assign axi_slave_intf[i].arburst = axi_master_intf[i].arburst;
  assign axi_slave_intf[i].rready  = axi_master_intf[i].rready;

  // Slave-to-master signals
  assign axi_master_intf[i].awready = axi_slave_intf[i].awready;
  assign axi_master_intf[i].wready  = axi_slave_intf[i].wready;

  assign axi_master_intf[i].bvalid = axi_slave_intf[i].bvalid;
  assign axi_master_intf[i].bid    = axi_slave_intf[i].bid;
  assign axi_master_intf[i].bresp  = axi_slave_intf[i].bresp;

  assign axi_master_intf[i].arready = axi_slave_intf[i].arready;
  assign axi_master_intf[i].rvalid  = axi_slave_intf[i].rvalid;
  assign axi_master_intf[i].rid     = axi_slave_intf[i].rid;
  assign axi_master_intf[i].rdata   = axi_slave_intf[i].rdata;
  assign axi_master_intf[i].rresp   = axi_slave_intf[i].rresp;
  assign axi_master_intf[i].rlast   = axi_slave_intf[i].rlast;

  initial begin 
 uvm_config_db#(virtual axi_master_if)::set(null, "uvm_test_top", $sformatf("axi_master_vif[%0d]",i), axi_master_intf[i]);
 uvm_config_db#(virtual axi_slave_if)::set(null, "uvm_test_top", $sformatf("axi_slave_vif[%0d]",i), axi_slave_intf[i]);
  end

end
endgenerate

initial begin
uvm_config_db#(int)::set(null, "uvm_test_top","num_of_agents",num_of_agt);
run_test();
end


  /*initial begin
    for (int j = 0; j < num_of_agt; j++)
    uvm_config_db#(virtual axi_master_if)::set(null, "uvm_test_top", $sformatf("axi_master_vif[%0d]",j), axi_master_intf[j]);
    for (int j = 0; j < num_of_agt; j++)
    uvm_config_db#(virtual axi_slave_if)::set(null, "uvm_test_top", $sformatf("axi_slave_vif[%0d]",j), axi_slave_intf[j]);
    run_test();
  end*/

endmodule : axi_tb_top
