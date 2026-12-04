// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_seq-item.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM sequence item (transaction) skeleton for axi_master UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_SEQ_ITEM_SV
`define AXI_MASTER_SEQ_ITEM_SV

class axi_master_seq_item extends uvm_sequence_item;

  rand txn_t w_r_bit;
  rand axi_version_e axi_version; //gets value from config_db in seq.

 //AW channel- write address
  
  bit awvalid;
  bit awready;

  rand bit [`ID_WIDTH-1:0] awid; 
  rand bit [`ADDR_WIDTH-1:0]awaddr; 
  rand bit [7:0] awlen;// beats = len+1
  rand size_t  awsize;// bytes =2^size
  rand burst_t awburst; // 0:fixed,1:incr,2:wrap,3:reserved

   //W channel - write data

  bit wvalid;
  bit wready;

  bit  wlast;

  rand bit [`ID_WIDTH-1:0] wid; //for axi3 
  rand bit [`DATA_WIDTH-1:0] wdata []; //configurable
  rand bit [`STRB_WIDTH-1:0] wstrb []; //depends on wdata
    
  //B channel - write response
  
  bit bvalid;
  bit bready;

  bit [`ID_WIDTH-1:0] bid;  
  resp_t bresp; //0:okay,1:exokay,2:slverr,3:decerr

  //AR channel - read address
  
  bit arvalid;
  bit arready;

  rand bit [`ID_WIDTH-1:0] arid;
  
  rand bit [`ADDR_WIDTH-1:0]araddr; 
  rand bit [7:0] arlen; // beats = len+1
  rand size_t  arsize; // bytes =2^size
  rand burst_t  arburst; //enum
  
  //R channel - read data
  
  bit rvalid;
  bit rready;

  bit rlast;

  bit [`ID_WIDTH-1:0] rid; 
  bit [`DATA_WIDTH-1:0] rdata []; //configurable
  resp_t rresp []; //enum


  //------------------------------  FIELD REGISTRATION  ------------------------------------------

 `uvm_object_utils_begin(axi_master_seq_item)
  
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

  //------------------------------ TEMP CONSTRAINTS  ------------------------------------------


//constraint align_add_c {awaddr % (2**awsize) == 0; araddr % (2**arsize) == 0 ;} //aligned as per bytes,only when req.
// constraint strb {foreach (wstrb[i]) wstrb[i] == '1;}
constraint any {if(w_r_bit == READ) foreach(wdata[i]) wdata[i] == 0;}
constraint anyt {if(w_r_bit == WRITE) {arlen==0;arsize==0;araddr==0;arburst==0;}}
constraint anyth {soft awlen < 9;soft arlen < 9;} //temporary for limited wdata beats
//constraint anythi {w_r_bit dist {WRITE:=`WR_RATIO, READ:=`RD_RATIO};} // as per req.


  //------------------------------  CONSTRAINTS  ------------------------------------------

        
constraint len_acc_to_burst_c {
  if (awburst == WRAP)
    awlen inside {1,3,7,15};

  if (arburst == WRAP)
    arlen inside {1,3,7,15}; 

  if (arburst == FIXED)
     arlen inside {[0:15]};

  if (awburst == FIXED)
     awlen inside {[0:15]};
}

constraint axi_version_len_c {solve axi_version before awburst,arburst,awlen,arlen;
  if (axi_version == AXI_3 && awburst == INCR) awlen inside {[0:15]};
  if (axi_version == AXI_3 && arburst == INCR) arlen inside {[0:15]};
}

constraint w_id {solve awid before wid;wid == awid;}
//constraint r_id {solve arid before rid;rid == arid;}

constraint data_wsize_to_awlen_c {solve awlen before wdata; wdata.size() == int'(awlen)+1; wstrb.size() == int'(awlen)+1;} //data arr size as per beats
//constraint data_rsize_to_arlen_c {solve arlen before rdata;rdata.size() == arlen+1'd1;} //as rdata is not randomized it is conflicting
 
constraint wrap_align_c {if(awburst==WRAP) awaddr % (2**awsize) == 0 ; if(arburst == WRAP) araddr %(2**arsize) == 0;} //only wrap aligned

constraint wsize_upto_bus_width_c { awsize inside {[0:$clog2 (`DATA_WIDTH/8)]} ;} // awsize limited to bus size
constraint rsize_upto_bus_width_c { arsize inside {[0:$clog2 (`DATA_WIDTH/8)]} ;} // arsize limited to bus size
 
constraint w_page_boundary_c {if (awburst != WRAP) ((awlen+1) * (1<<awsize)) <= (4096 - awaddr[11:0]) ;} //for bytes, you can write (2**awsize) also 
constraint r_page_boundary_c {if (arburst != WRAP) ((arlen+1) * (1<<arsize)) <= (4096 - araddr[11:0]) ;} //for bytes, you can write (2**arsize) also

// ======================================== FUNCTIONS ===============================================

  function new(string name = "axi_master_seq_item");
    super.new(name);
  endfunction : new

// ======================================== STRB calculation =======================================
function void post_randomize();

if(w_r_bit == WRITE) begin

  int unsigned bus_data_bytes; 
  int unsigned axsize_bytes;  
  int unsigned burst_beats;
  int unsigned container_size;

  int unsigned lower_byte_lane;
  int unsigned upper_byte_lane;

  bit [`ADDR_WIDTH-1:0] start_addr;
  bit [`ADDR_WIDTH-1:0] addr;
  bit [`ADDR_WIDTH-1:0] aligned_addr;
  bit [`ADDR_WIDTH-1:0] wrap_boundary;
  bit [`ADDR_WIDTH-1:0] wrap_limit;

  bit aligned;
  bit [`STRB_WIDTH-1:0] strb;

  // 1. Initialize transaction parameters

  bus_data_bytes = `DATA_WIDTH / 8;
  axsize_bytes   = 1 << awsize;
  burst_beats    = int'(awlen) + 1; 

  start_addr = awaddr;
  addr       = start_addr;

  // Align address to the transfer-size boundary
  aligned_addr = (start_addr / axsize_bytes)
                 * axsize_bytes;

  aligned = (start_addr == aligned_addr);

  wrap_boundary = '0;
  wrap_limit    = '0;

  // 2. Calculate WRAP boundaries

  if (awburst == WRAP) begin

    container_size = axsize_bytes * burst_beats;
    wrap_boundary = (start_addr / container_size)
                    * container_size;
    wrap_limit = wrap_boundary + container_size;

  end

  // 3. Generate WSTRB for every beat

  for (int i = 0; i < burst_beats; i++) begin 

     strb = '0; // Resetfor every beat

    lower_byte_lane = addr % bus_data_bytes;

    if (aligned) begin

      upper_byte_lane = lower_byte_lane
                        + axsize_bytes - 1;

    end
    else  
     upper_byte_lane = (aligned_addr % bus_data_bytes)+ axsize_bytes - 1; // Special calculation for the first unaligned beat

    // Set valid byte lanes
    for (int j = lower_byte_lane;j <= upper_byte_lane;j++) begin
      if (j < `STRB_WIDTH) strb[j] = 1'b1;
    end

       wstrb[i] = strb; // Store strobe for this beat
//       wstrb[i] = 4'b1010; // temp for read after write test

    // ----------------------------------------------
    // Calculate next beat address
    // ----------------------------------------------

    case (awburst)

      // FIXED
      FIXED: begin
      //nothing required here
      end

      // INCR
      INCR: begin

        if (!aligned)
          addr = aligned_addr + axsize_bytes;
        else
          addr = addr + axsize_bytes;

        aligned_addr = addr;
        aligned      = 1'b1;

      end

      // WRAP
      WRAP: begin

        addr = addr + axsize_bytes;

        if (addr >= wrap_limit)
          addr = wrap_boundary;

        aligned_addr = addr;
        aligned      = 1'b1;

      end

      default:`uvm_error("WSTRB_GEN","Invalid AWBURST encoding")
    endcase
  end
  end
endfunction

// ======================================= Print calculated strb & txn ======================================
function void print_strb_calc();

if(w_r_bit == WRITE) begin
  int unsigned bus_data_bytes;
  int unsigned axsize_bytes;
  int unsigned burst_beats;
  int unsigned container_size;

  int unsigned lower_byte_lane;
  int unsigned upper_byte_lane;

  bit [`ADDR_WIDTH-1:0] start_addr;
  bit [`ADDR_WIDTH-1:0] addr;
  bit [`ADDR_WIDTH-1:0] aligned_addr;
  bit [`ADDR_WIDTH-1:0] wrap_boundary;
  bit [`ADDR_WIDTH-1:0] wrap_limit;

  bit aligned;

  // --------------------------------------------------
  // 1. Initialize parameters (same as post_randomize)
  // --------------------------------------------------

  bus_data_bytes = `DATA_WIDTH / 8;
  axsize_bytes   = 1 << awsize;
  burst_beats    = int'(awlen) + 1;

  start_addr = awaddr;
  addr       = start_addr;

  // Align address to transfer-size boundary
  aligned_addr = (start_addr / axsize_bytes)
                 * axsize_bytes;

  aligned = (start_addr == aligned_addr);

  wrap_boundary = '0;
  wrap_limit    = '0;

  // Calculate WRAP boundaries
  if (awburst == 2'b10) begin

    container_size = axsize_bytes * burst_beats;

    wrap_boundary = (start_addr / container_size)
                    * container_size;

    wrap_limit = wrap_boundary + container_size;

  end

  // --------------------------------------------------
  // 2. Print transaction header
  // --------------------------------------------------

  $display("");
  $display("==============================================================");
  $display("                 AXI WRITE BEAT DETAILS");
  $display("==============================================================");

  $display("AWID    = 0x%0h | AWADDR = 0x%0h | AWLEN = %0d",
           awid, awaddr, awlen);

  $display("AWSIZE  = %0d (%0d bytes) | AWBURST = %s",
           awsize, axsize_bytes,
           (awburst == 2'b00) ? "FIXED" :
           (awburst == 2'b01) ? "INCR"  :
           (awburst == 2'b10) ? "WRAP"  : "RESERVED");

  $display("--------------------------------------------------------------");

  $display("%-6s %-12s %-12s %-12s %-12s %-12s",
           "BEAT", "AWADDR", "WSTRB", "WDATA",
           "LOWER_LANE", "UPPER_LANE");

  $display("--------------------------------------------------------------");

  // --------------------------------------------------
  // 3. Display every beat
  // --------------------------------------------------

  for (int i = 0; i < burst_beats; i++) begin

    // Calculate byte lanes
    lower_byte_lane = addr % bus_data_bytes;

    if (aligned) begin

      upper_byte_lane = lower_byte_lane
                        + axsize_bytes - 1;

    end
    else begin

      upper_byte_lane = (aligned_addr % bus_data_bytes)
                        + axsize_bytes - 1;

    end

    // Print beat details
    if (i < wstrb.size() && i < wdata.size()) begin

      $display("%-6d 0x%-10h %04b        %-12h    %-12d %-12d",
               i,
               addr,
               wstrb[i],
               wdata[i],
               lower_byte_lane,
               upper_byte_lane);

    end
    else if (i < wstrb.size()) begin

      $display("%-6d 0x%-10h %04b %-12s %-12d %-12d",
               i,
               addr,
               wstrb[i],
               "<NO WDATA>",
               lower_byte_lane,
               upper_byte_lane);

    end
    else begin

      $display("%-6d 0x%-10h %-12s %-12s %-12d %-12d",
               i,
               addr,
               "<NO WSTRB>",
               "<NO WDATA>",
               lower_byte_lane,
               upper_byte_lane);

    end

    // ------------------------------------------------
    // 4. Advance address (same as post_randomize)
    // ------------------------------------------------

    case (awburst)

      // FIXED: address remains unchanged
      FIXED : begin
        // No update
      end

      // INCR: increment by transfer size
      INCR : begin

        if (!aligned)
          addr = aligned_addr + axsize_bytes;
        else
          addr = addr + axsize_bytes;

        aligned_addr = addr;
        aligned      = 1'b1;

      end

      // WRAP: increment and wrap at boundary
      WRAP : begin

        addr = addr + axsize_bytes;

        if (addr >= wrap_limit)
          addr = wrap_boundary;

        aligned_addr = addr;
        aligned      = 1'b1;

      end

      default: begin
        `uvm_error("AXI_DISPLAY",
                   "Invalid AWBURST encoding")
      end

    endcase

  end

  $display("==============================================================");
  $display("");

  end
  else begin
      `uvm_info("POST_RAND","--------------------------------------------------------",UVM_NONE)
      `uvm_info("POST_RAND","-------- READ TXN - NO STRB CALCULATION REQUIRED -------",UVM_NONE)
      `uvm_info("POST_RAND","--------------------------------------------------------\n",UVM_NONE)
      end

endfunction

  virtual function void pro_print(string tag = "AXI_TXN");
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


endclass : axi_master_seq_item

`endif // AXI_MASTER_SEQ_ITEM_SV
