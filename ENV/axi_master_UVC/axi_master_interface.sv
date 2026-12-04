// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_interface.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : Pin-level interface skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_INTERFACE_SV
`define AXI_MASTER_INTERFACE_SV

`include "axi_defines.sv"

interface axi_master_if (input bit aclk,input bit areset_n);
  
// bit aclk;
// bit areset_n;
//AW channel- write address
  
  logic awvalid;
  logic awready;

  logic [`ID_WIDTH-1:0] awid;
  
  logic [`ADDR_WIDTH-1:0]awaddr; 
  logic [7:0] awlen;// beats = len+1
  logic [2:0] awsize;// bytes =2^size
  logic [1:0] awburst; // 0:fixed,1:incr,2:wrap,3:reserved
  
  //W channel - write data
  
  logic wvalid;
  logic wready;

  logic [`ID_WIDTH-1:0] wid; 
  logic [`DATA_WIDTH-1:0] wdata; //configurable
  logic [`STRB_WIDTH-1:0] wstrb; //depends on wdata
  logic        wlast;
  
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
  // Driver Clocking Block
  // ---------------------------------------------------------------------------
  clocking drv_cb @(posedge aclk);
  default input #1step  output #1step;
  input awready,wready,bvalid,bid,bresp,rvalid,rid,rresp,arready,rlast,rdata;
  output awvalid,awid,awaddr,awlen,awsize,awburst,wvalid,wid,wdata,wlast,wstrb,bready,arvalid,arid,araddr,arlen,arsize,arburst,rready;
  endclocking : drv_cb

  // ---------------------------------------------------------------------------
  // Monitor Clocking Block
  // ---------------------------------------------------------------------------
  clocking mon_cb @(posedge aclk);
default input #1step;
  input awready,wready,arready,rvalid,rlast,rdata,rresp,awvalid,awid,awaddr,awlen,awsize,awburst,wvalid,wid,wdata,wlast,wstrb,bready,arvalid,arid,araddr,arlen,arsize,arburst,rready,rid,bid,bresp,bvalid;
  endclocking : mon_cb


  // ---------------------------------------------------------------------------
  // Modports
  // ---------------------------------------------------------------------------
  modport DRV (input aclk, input areset_n, clocking drv_cb);
  modport MON (input aclk, input areset_n, clocking mon_cb);

endinterface : axi_master_if

//incr can have upto 256 bursts, wrap & fixed upto 16 only
//wrap can have 2,4,8,16 beats & addr. aligned 
// at reset,drive Ar/aw/wvalid low

`endif // AXI_MASTER_INTERFACE_SV
