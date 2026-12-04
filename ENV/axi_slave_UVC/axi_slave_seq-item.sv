// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_seq-item.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM sequence item (transaction) skeleton for axi_slave UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_SEQ_ITEM_SV
`define AXI_SLAVE_SEQ_ITEM_SV

class axi_slave_seq_item extends uvm_sequence_item;

  txn_t w_r_bit;
  axi_version_e axi_version; //gets value from config_db in seq.

  //AW channel- write address
  
  bit awvalid;
  bit awready;

  bit [`ID_WIDTH-1:0] awid; 
  bit [`ADDR_WIDTH-1:0]awaddr; 
  bit [7:0] awlen;// beats = len+1
  size_t  awsize;// bytes =2^size
  burst_t awburst; // 0:fixed,1:incr,2:wrap,3:reserved

   //W channel - write data

  bit wvalid;
  bit wready;

  bit  wlast;

  bit [`ID_WIDTH-1:0] wid; //for axi3 
  bit [`DATA_WIDTH-1:0] wdata []; //configurable
  bit [`STRB_WIDTH-1:0] wstrb []; //depends on wdata
    
  //B channel - write response
  
  bit bvalid;
  bit bready;

  bit [`ID_WIDTH-1:0] bid;  
  resp_t bresp; //0:okay,1:exokay,2:slverr,3:decerr

  //AR channel - read address
  
  bit arvalid;
  bit arready;

  bit [`ID_WIDTH-1:0] arid;
  
  bit [`ADDR_WIDTH-1:0]araddr; 
  bit [7:0] arlen; // beats = len+1
  size_t  arsize; // bytes =2^size
  burst_t  arburst; //enum
  
  //R channel - read data
  
  bit rvalid;
  bit rready;

  bit rlast;

  bit [`ID_WIDTH-1:0] rid; 
  bit [`DATA_WIDTH-1:0]rdata []; //configurable
  resp_t rresp []; //enum


  //------------------------------  FIELD REGISTRATION  ------------------------------------------

 `uvm_object_utils_begin(axi_slave_seq_item)

    `uvm_field_enum(txn_t,w_r_bit, UVM_ALL_ON)
    `uvm_field_enum(axi_version_e ,axi_version, UVM_ALL_ON)


  // AW channel
  `uvm_field_int(awvalid, UVM_ALL_ON)
  `uvm_field_int(awready, UVM_ALL_ON)
  `uvm_field_int(awid,    UVM_ALL_ON)
  `uvm_field_int(awaddr,  UVM_ALL_ON)
  `uvm_field_int(awlen,   UVM_ALL_ON)
  `uvm_field_enum(size_t,awsize,  UVM_ALL_ON)
  `uvm_field_enum(burst_t, awburst, UVM_ALL_ON)

  // W channel
  `uvm_field_int(wvalid, UVM_ALL_ON)
  `uvm_field_int(wready, UVM_ALL_ON)
  `uvm_field_int(wlast,  UVM_ALL_ON)
  `uvm_field_array_int(wdata, UVM_ALL_ON)
  `uvm_field_array_int(wstrb,  UVM_ALL_ON)

  // B channel
  `uvm_field_int(bvalid, UVM_ALL_ON)
  `uvm_field_int(bready, UVM_ALL_ON)
  `uvm_field_int(bid,    UVM_ALL_ON)
  `uvm_field_enum(resp_t, bresp, UVM_ALL_ON)

  // AR channel
  `uvm_field_int(arvalid, UVM_ALL_ON)
  `uvm_field_int(arready, UVM_ALL_ON)
  `uvm_field_int(arid,    UVM_ALL_ON)
  `uvm_field_int(araddr,  UVM_ALL_ON)
  `uvm_field_int(arlen,   UVM_ALL_ON)
  `uvm_field_enum(size_t,arsize,  UVM_ALL_ON)
  `uvm_field_enum(burst_t, arburst, UVM_ALL_ON)

  // R channel
  `uvm_field_int(rvalid, UVM_ALL_ON)
  `uvm_field_int(rready, UVM_ALL_ON)
  `uvm_field_array_int(rdata,UVM_ALL_ON) //array
  `uvm_field_array_enum(resp_t,rresp,UVM_ALL_ON) //enum
  `uvm_field_int(rlast,UVM_ALL_ON)

`uvm_object_utils_end

  function new(string name = "axi_slave_seq_item");
    super.new(name);
  endfunction : new

  virtual function void pro_print(string tag = "SLAVE_AXI_TXN");
    $display("");
    $display("================================================================================");
    $display("                     %s [%s]", tag, get_name());
    $display("================================================================================");
    // 1) Transaction Type & 2) AXI Version
    $display("  Transaction Type (w_r_bit)    : %s", w_r_bit.name());
    $display("  Protocol Version (axi_version): %s", axi_version.name());
    $display("--------------------------------------------------------------------------------");

    // =========================================================================
    // WRITE TRANSACTION ONLY
    // =========================================================================
    if (w_r_bit == WRITE) begin
      // AW Channel (Write Address)
      $display("  [AW Channel - Write Address]");
      $display("    AWID    : 0x%0h", awid);
      $display("    AWADDR  : 0x%08h", awaddr);
      $display("    AWLEN   : %0d (%0d beats)", awlen, awlen + 1);
      $display("    AWSIZE  : %s (%0d bytes/beat)", awsize.name(), (1 << awsize));
      $display("    AWBURST : %s", awburst.name());
      $display("--------------------------------------------------------------------------------");

      // W Channel (Write Data)
      $display("  [W Channel - Write Data]");
      if (axi_version == AXI_3) begin
        $display("    WID     : 0x%0h", wid);
      end
      $display("    WLAST   : %0b", wlast);

      if (wdata.size() == 0) begin
        $display("    WDATA   : <EMPTY / NOT SAMPLED>");
      end
      else begin
        $display("    Payload Beats (%0d beats):", wdata.size());
        $display("      %-8s  %-14s  %-12s", "BEAT", "WDATA", "WSTRB");
        for (int i = 0; i < wdata.size(); i++) begin
          string strb_str;
          if (i < wstrb.size())
            strb_str = $sformatf("'b%0b (0x%0h)", wstrb[i], wstrb[i]);
          else
            strb_str = "<NO STRB>";

          $display("      [%-4d]   0x%-12h  %s", i, wdata[i], strb_str);
        end
      end
      $display("--------------------------------------------------------------------------------");

      // B Channel (Write Response)
      $display("  [B Channel - Write Response]");
      $display("    BID     : 0x%0h", bid);
      $display("    BRESP   : %s", bresp.name());
    end

    // =========================================================================
    // READ TRANSACTION ONLY
    // =========================================================================
    else if (w_r_bit == READ) begin
      // AR Channel (Read Address)
      $display("  [AR Channel - Read Address]");
      $display("    ARID    : 0x%0h", arid);
      $display("    ARADDR  : 0x%08h", araddr);
      $display("    ARLEN   : %0d (%0d beats)", arlen, arlen + 1);
      $display("    ARSIZE  : %s (%0d bytes/beat)", arsize.name(), (1 << arsize));
      $display("    ARBURST : %s", arburst.name());
      $display("--------------------------------------------------------------------------------");

      // R Channel (Read Data)
      $display("  [R Channel - Read Data]");
      $display("    RID     : 0x%0h", rid);
      $display("    RLAST   : %0b", rlast);

      if (rdata.size() == 0) begin
        $display("    RDATA   : <EMPTY / NOT SAMPLED>");
      end
      else begin
        $display("    Payload Beats (%0d beats):", rdata.size());
        $display("      %-8s  %-14s  %-10s", "BEAT", "RDATA", "RRESP");
        for (int i = 0; i < rdata.size(); i++) begin
          string resp_str;
          if (i < rresp.size())
            resp_str = rresp[i].name();
          else
            resp_str = "<NO RESP>";

          $display("      [%-4d]   0x%-12h  %s", i, rdata[i], resp_str);
        end
      end
    end

    // Safety fallback for uninitialized items
    else begin
      $display("  [UNKNOWN TRANSACTION TYPE]");
    end

    $display("================================================================================\n");
  endfunction : pro_print

endclass : axi_slave_seq_item

`endif // AXI_SLAVE_SEQ_ITEM_SV



