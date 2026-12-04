// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_interface.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Pin-level interface skeleton for axi_slave UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_INTERFACE_SV
`define AXI_SLAVE_INTERFACE_SV

`include "axi_defines.sv"

interface axi_slave_if (input logic aclk,input logic areset_n);

//AW channel- write address

  logic awvalid;
  logic awready;

  logic [`ID_WIDTH-1:0] awid;
  
  logic [`ADDR_WIDTH-1:0]awaddr; 
  logic [7:0] awlen; // beats = len+1
  logic [2:0] awsize; // bytes =2^size
  logic [1:0] awburst; // 0:fixed,1:incr,2:wrap,3:reserved
  
  //W channel - write data
  
  logic wvalid;
  logic wready;

  logic [`ID_WIDTH-1:0]   wid;
  logic [`DATA_WIDTH-1:0] wdata; //configurable
  logic [`STRB_WIDTH-1:0] wstrb; //depends on wdata
  logic                   wlast;
  
  //B channel - write response
  
  logic bvalid;
  logic bready;

  logic [`ID_WIDTH-1:0] bid; 
  logic [1:0] bresp; //0:okay,1:exokay,2:slverr,3:decerr
  
  //AR channel - read address
  
  logic arvalid;
  logic arready;

  logic [`ID_WIDTH-1:0] arid;
  
  logic [`ADDR_WIDTH-1:0]araddr; 
  logic [7:0] arlen; // beats = len+1
  logic [1:0] arsize; // bytes =2^size
  logic [1:0] arburst; //enum
  
  //R channel - read data
  
  logic rvalid;
  logic rready;
  logic rlast;

  logic [`ID_WIDTH-1:0] rid; 
 
  logic [`DATA_WIDTH-1:0]rdata; //configurable
  logic [1:0] rresp; //enum

  // ---------------------------------------------------------------------------
  // Clocking Blocks
  // ---------------------------------------------------------------------------
  clocking drv_cb @(posedge aclk);
  default input #1step  output #1step;
  output awready,wready,arready,rvalid,rlast,rdata,rresp,bvalid,bresp,bid,rid;
  input awvalid,awid,awaddr,awlen,awsize,awburst,wvalid,wdata,wlast,wstrb,bready,arvalid,arid,araddr,arlen,arsize,arburst,rready;
  endclocking : drv_cb

  clocking mon_cb @(posedge aclk);
   default input #1step;
  input awready,wready,arready,rvalid,rlast,rdata,rresp,awvalid,awid,awaddr,awlen,awsize,awburst,wid,wvalid,wdata,wlast,wstrb,bvalid,bready,bresp,arvalid,arid,araddr,arlen,arsize,arburst,rready,bid,rid; 
  endclocking : mon_cb

  // ----------------------------------------------------------------------------

  modport DRV (clocking drv_cb, input areset_n);
  modport MON (clocking mon_cb, input areset_n);


endinterface : axi_slave_if

`endif // AXI_SLAVE_INTERFACE_SV
