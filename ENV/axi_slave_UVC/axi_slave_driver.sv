// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_driver.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM driver skeleton for axi_slave UVC: converts axi_slave_seq_item into interface pin activity.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_DRIVER_SV
`define AXI_SLAVE_DRIVER_SV

class axi_slave_driver extends uvm_driver #(axi_slave_seq_item);

  `uvm_component_utils(axi_slave_driver)

  virtual axi_slave_if.DRV vif;
  axi_slave_agt_config cfg;
  bit [`ID_WIDTH-1:0] got_awid [$];
  bit [`ID_WIDTH-1:0] got_arid [$];
  bit [`ID_WIDTH-1:0] arlen_q [$];
  int unsigned wtxn_counter;
  uvm_analysis_imp#(axi_slave_seq_item,axi_slave_driver) mem_imp;
  axi_slave_seq_item rdata_q [$];


  function new(string name = "axi_slave_driver", uvm_component parent = null);
    super.new(name, parent);
    mem_imp = new("import from memeory",this);
  endfunction : new

function void write(axi_slave_seq_item rdata_tx);
rdata_q.push_back(rdata_tx);
endfunction
  // ---------------------------------------------------------------------------
  // UVM Phases
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_slave_agt_config)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal("NOCFG", "axi_slave_agt_config not found in config_db")
    end
    vif = cfg.vif;
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
/*//    forever begin
      wait (vif.areset_n === 1'b1);
      @(vif.drv_cb);
      `uvm_info("SLV_DRV","welcome to run_phase",UVM_NONE)
      fork

        begin
//          forever begin
//            seq_item_port.get_next_item(req);
            drive_item();
//            seq_item_port.item_done();
//          end
        end

        begin
          wait (vif.areset_n !== 1'b1);
          reset_signals();
          `uvm_info("SLV_DRV","MID -reset asserted disabled fork threads",UVM_NONE)
        end

      join_any
      disable fork;
//    end*/
//forever begin
  wait (vif.areset_n === 1'b1);
  reset_signals();
//  drive_item();
  fork
     aw_channel();
     w_channel();
     b_channel();
     ar_channel();
     r_channel();
   join_none

//end
  endtask : run_phase

  virtual task drive_item();
    forever begin
/*//    vif.drv_cb.wready <=1;
//    vif.drv_cb.bvalid <=1;
//    vif.drv_cb.bresp  <=0;
//    vif.drv_cb.bid    <=;

    vif.drv_cb.arready<=1;
    vif.drv_cb.rvalid <=1;
    vif.drv_cb.rresp  <=0;
    vif.drv_cb.rlast  <=1;
   @(vif.drv_cb);*/
    end
  endtask : drive_item

  // Drive default / idle values during reset
  virtual function void reset_signals();
  vif.drv_cb.bvalid <=0;
  vif.drv_cb.rvalid <=0;
  endfunction : reset_signals

  task aw_channel();
  forever begin

  vif.drv_cb.awready<=1;
  if(vif.drv_cb.awvalid) got_awid.push_back(vif.drv_cb.awid);
  @(vif.drv_cb);

  end
  endtask

  task w_channel();
  
  forever begin

  vif.drv_cb.wready<=1;
  if(vif.drv_cb.wvalid && vif.drv_cb.wlast) wtxn_counter++;
  @(vif.drv_cb);

  end
  endtask

  task b_channel();
  forever begin

  wait(wtxn_counter>0);
//   @(vif.drv_cb);
 
  vif.drv_cb.bvalid<=1;
  vif.drv_cb.bid   <= got_awid.pop_front();
  vif.drv_cb.bresp <= 'b00;

  @(vif.drv_cb iff vif.drv_cb.bready);wtxn_counter--;
  if(wtxn_counter==0)vif.drv_cb.bvalid<=0;
//     @(vif.drv_cb);

  end
  endtask

  task ar_channel();
  forever begin

  vif.drv_cb.arready<=1;
  @(vif.drv_cb);
  
     if(vif.drv_cb.arvalid) begin 
      got_arid.push_back(vif.drv_cb.arid);
      arlen_q.push_back(int'(vif.drv_cb.arlen));
     end
  
  end
  endtask

  task r_channel();
  int unsigned got_arlen,read_id;
  axi_slave_seq_item rd_tx;
  forever begin

 wait(rdata_q.size > 0);
 rd_tx = rdata_q.pop_front();
 got_arlen = rd_tx.arlen;
 read_id   = rd_tx.rid;

 for(int i=0; i <=got_arlen; i++)begin
  vif.drv_cb.rvalid<= 1;
  vif.drv_cb.rid   <= read_id;  
  vif.drv_cb.rdata <= rd_tx.rdata[i];
  vif.drv_cb.rresp <= rd_tx.rresp[i];
  vif.drv_cb.rlast <= (i==got_arlen) ? 1'b1 : 1'b0;

  @(vif.drv_cb iff vif.drv_cb.rready);
  `uvm_info("SLV_DRV",$sformatf("R channel: driven[%0d] read beat out of[%0d beats]",i,got_arlen+1),UVM_NONE)
//  vif.drv_cb.rlast <= 0;
  end
  vif.drv_cb.rlast <= 0;
  vif.drv_cb.rvalid<= 0;

  end
  endtask

endclass : axi_slave_driver

`endif // AXI_SLAVE_DRIVER_SV
