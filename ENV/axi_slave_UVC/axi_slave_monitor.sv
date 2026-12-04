// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_monitor.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM monitor skeleton for axi_slave UVC: samples interface pins and broadcasts axi_slave_seq_item.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_MONITOR_SV
`define AXI_SLAVE_MONITOR_SV

class axi_slave_monitor extends uvm_monitor;

  `uvm_component_utils(axi_slave_monitor)

  virtual axi_slave_if.MON vif;
  axi_slave_agt_config cfg;
  axi_slave_seq_item tx;
  axi_slave_seq_item wr_aaq [bit [`ID_WIDTH-1:0]] [$]; //associative array of queue
  axi_slave_seq_item rd_aaq [bit [`ID_WIDTH-1:0]] [$]; //associative array of queue
  bit [`ID_WIDTH-1:0] id_q [$]; // for axi4 adjustment

  uvm_analysis_port #(axi_slave_seq_item) ap_for_mem, ap_for_sb;

  function new(string name = "axi_slave_monitor", uvm_component parent = null);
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
    vif = cfg.vif;
    ap_for_mem  = new("slave_mon_ap_for_mem_in_seqr", this);
    ap_for_sb  = new("slave_mon_ap_for_scoreboard", this);
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
   forever begin

    wait (vif.areset_n === 1'b1);
    @(vif.mon_cb);

     fork

      aw_channel();
      w_channel();
      b_channel();
      ar_channel();
      r_channel();

    begin 
     wait(vif.areset_n === 0);
    end

    join_any
    disable fork;
   end

  endtask : run_phase

//---------------------------------------------     AW      ----------------------------------------
  virtual task aw_channel();
  axi_slave_seq_item tx;
  
  forever begin

  @(vif.mon_cb iff(vif.mon_cb.awvalid && vif.mon_cb.awready));
  tx = axi_slave_seq_item::type_id::create("slv_mon_aw_tx");

  tx.awid   = vif.mon_cb.awid; 
  tx.axi_version = cfg.axi_version;
  if(cfg.axi_version==AXI_4) id_q.push_back(vif.mon_cb.awid); //for local purpose in axi4
  tx.awaddr = vif.mon_cb.awaddr;
  tx.awlen  = vif.mon_cb.awlen;
  tx.awsize = size_t'(vif.mon_cb.awsize);
  tx.awburst= burst_t'(vif.mon_cb.awburst);
  tx.w_r_bit= WRITE;

  wr_aaq[tx.awid].push_back(tx);
  `uvm_info("SLV_MON",$sformatf("AW got txn: id=%0h addr=%0h len=%0h size=%s burst=%s",tx.awid,tx.awaddr,tx.awlen,tx.awsize,tx.awburst),UVM_NONE)

  end //forever ends here
  endtask

//---------------------------------------------     W      ----------------------------------------

 
  virtual task w_channel();
  axi_slave_seq_item tx;
  bit [`DATA_WIDTH-1:0] wdata_q [$];
  bit [`STRB_WIDTH-1:0] wstrb_q [$];
  bit [`ID_WIDTH-1:0] cur_id;
  logic [`ID_WIDTH-1:0] last_id;
  bit last_b;
  int unsigned ind_zero,beat_counter; //means [0],[1]fr... (for axi_4 only)
  
 forever begin

  @(vif.mon_cb iff (vif.mon_cb.wvalid && vif.mon_cb.wready));
  #0;
  beat_counter++;
  
  case(cfg.axi_version)

  AXI_4 : begin

    if(id_q.size>0 && (beat_counter==1)) begin //check awid available or not
      cur_id = id_q[0];

        if(last_id === cur_id)begin
          ind_zero++;
          `uvm_info("SLV_MON",$sformatf("AXI_4: SPECIAL CASE: back to back same ID detected (current=%0h last=%0h index=%0d on [%0dst]beat)",cur_id,last_id,ind_zero,beat_counter),UVM_NONE) 
          tx = wr_aaq[cur_id][ind_zero];
          ind_zero=0;
        end
        else begin
           ind_zero = 0;
           `uvm_info("SLV_MON",$sformatf("AXI_4: diffrent ID (current=%0h last=%0h index=%0d on [%0dst]beat)",cur_id,last_id,ind_zero,beat_counter),UVM_NONE) 
           tx = wr_aaq[cur_id][ind_zero];
           end

    end
    else if(id_q.size == 0)
    `uvm_error("SLV_MON","W channel running ahead,it has not got AWID to use in W channel-4")

    wdata_q.push_back(vif.mon_cb.wdata);
    wstrb_q.push_back(vif.mon_cb.wstrb);
    last_b = vif.mon_cb.wlast;

    if(last_b)begin
//    wdata_q.push_back(vif.mon_cb.wdata);
//    wstrb_q.push_back(vif.mon_cb.wstrb);
    tx.wlast = 1'b1;
    tx.wdata = wdata_q;
    tx.wstrb = wstrb_q;

    wdata_q.delete();
    wstrb_q.delete();

    last_id = cur_id;
    void'(id_q.pop_front());//release id

    `uvm_info("SLV_MON",$sformatf("got last beat of txn ID = %0h",cur_id),UVM_NONE)
    last_b = 0;
    beat_counter = 0;
    end //at wlast end
   end //axi_4 end

  AXI_3 : begin

  cur_id = vif.mon_cb.wid ; //assuming on all beats of 1 txn carries same id always
   if(beat_counter == 1)begin
    if(last_id === cur_id)begin
      ind_zero++;
    `uvm_info("SLV_MON",$sformatf("AXI_3: SPECIAL CASE: back to back same ID detected (current=%0h last=%0h index++=%0d on [%0dst]beat)",cur_id,last_id,ind_zero,beat_counter),UVM_NONE) 
      tx = wr_aaq[cur_id][ind_zero];
      ind_zero=0;
    end
    else begin
      ind_zero = 0;
//      $display($time,"Current_id = %0h--------------------------------",cur_id);
       if(wr_aaq.exists(cur_id) && wr_aaq[cur_id].size()>0)
          tx = wr_aaq[cur_id][ind_zero];
      else 
          `uvm_error("SLV_MON",$sformatf("W-AXI3: wr_aaq[cur_id=%0h][ind_zero] not exist[%0b]/size might be zero [%0b]",cur_id,wr_aaq.exists(cur_id),wr_aaq[cur_id].size>0))
    end
   end

    wdata_q.push_back(vif.mon_cb.wdata);
    wstrb_q.push_back(vif.mon_cb.wstrb);
    last_b = vif.mon_cb.wlast;

    if(last_b)begin
    tx.wid   = cur_id;
    tx.wlast = last_b;
    tx.wdata = wdata_q;
    tx.wstrb = wstrb_q;

    wdata_q.delete();
    wstrb_q.delete();

    last_id = cur_id;
//    tx.pro_print("MON:AXI_3_UPTO_W_CHANNEL");
    last_b = 0;
    beat_counter = 0;
    end
   end
  endcase
 end //forever ends here
endtask

//---------------------------------------------     B      ----------------------------------------
  virtual task b_channel();
  axi_slave_seq_item tx,whole_tx;
  bit [`ID_WIDTH-1:0] cur_id;
  bit [`ID_WIDTH-1:0] last_id;
  int unsigned b_counter;

   forever begin
   
    @(vif.mon_cb iff (vif.mon_cb.bvalid && vif.mon_cb.bready));
    b_counter++;
    `uvm_info("SLV_MON",$sformatf("===================  INTO B CHANNEL - MONITOR [%0d] times ID= %0h ==================",b_counter,vif.mon_cb.bid),UVM_NONE)
    #0;

      cur_id = vif.mon_cb.bid;
      tx = wr_aaq[cur_id].pop_front();
//      tx.pro_print();


       tx.bresp = resp_t'(vif.mon_cb.bresp);
       tx.bid   = vif.mon_cb.bid;

//       tx.pro_print();

       if(!$cast(whole_tx,tx.clone()))
         `uvm_fatal("SLV_MON","B channel: casting and cloning failed")
         else begin
             ap_for_mem.write(whole_tx); //sent to mem/seqr
             ap_for_sb.write(whole_tx); //sent to sb
             whole_tx.pro_print("SLV_MON_COLLECTED_WRITE_TXN");
//             `uvm_info("SLV_MON","-----------------------   SLAVE MONITOR COLLECTED WRITE TXN BELOW ------------------",UVM_NONE)
//              whole_tx.print();
             `uvm_info("SLV_MON",$sformatf("=================== WR-TXN MONITORING OVER  [%0d] times========================",b_counter),UVM_NONE)
             end
    
    end
  endtask



//---------------------------------------------     AR      ----------------------------------------
  virtual task ar_channel();
  axi_slave_seq_item tx,cloned_tx;

   forever begin

  @(vif.mon_cb iff (vif.mon_cb.arvalid && vif.mon_cb.arready));
  tx = axi_slave_seq_item::type_id::create("slv_mon_ar_tx");

  tx.araddr = vif.mon_cb.araddr;
  tx.arlen = vif.mon_cb.arlen;
  tx.arsize = size_t'(vif.mon_cb.arsize);
  tx.arburst = burst_t'(vif.mon_cb.arburst);
  tx.arid  = vif.mon_cb.arid;
  tx.w_r_bit = READ;
  tx.axi_version = cfg.axi_version;

  rd_aaq[tx.arid].push_back(tx);
  `uvm_info("SLV_MON",$sformatf("AR got txn: id=%0h addr=%0h len=%0h size=%s burst=%s",tx.arid,tx.araddr,tx.arlen,tx.arsize,tx.arburst),UVM_NONE)
  
  if(!$cast(cloned_tx,tx))
      `uvm_fatal("SLV_MON","AR channel $cast-clone for mem_ap failed")
  else ap_for_mem.write(cloned_tx);

     end
    endtask

    //---------------------------------------------     R      ----------------------------------------
  virtual task r_channel();
  axi_slave_seq_item tx,r_txn,whole_txn;
  bit [`DATA_WIDTH-1:0] rdata_q[$];
  resp_t rresp_q [$];
  bit rlast;
  bit [`ID_WIDTH-1:0] cur_id;
  logic [`ID_WIDTH-1:0] last_id;
  int unsigned ind_zero,beat_counter,rd_txn;


  forever begin
  @(vif.mon_cb iff (vif.mon_cb.rvalid && vif.mon_cb.rready));
    beat_counter++;
    cur_id = vif.mon_cb.rid;

    if(beat_counter==1)begin
     if(cur_id === last_id)begin
//        ind_zero++;
   `uvm_info("SLV_MON",$sformatf("READ-SPECIAL CASE: back to back same ID detected (current=%0h last=%0h index++=%0d on [%0dst]beat)",cur_id,last_id,ind_zero,beat_counter),UVM_NONE)
//   $display("at id=%0h index=%0d =%p",cur_id,ind_zero,rd_aaq[cur_id][ind_zero]);
//   $display("at id=%0h =%p",cur_id,rd_aaq[cur_id]);
        tx = rd_aaq[cur_id][0];
     end
     else tx = rd_aaq[cur_id][0];
    end

     tx.rid = vif.mon_cb.rid;
     rdata_q.push_back(vif.mon_cb.rdata);
     rresp_q.push_back(resp_t'(vif.mon_cb.rresp));
     rlast = vif.mon_cb.rlast;

     if(rlast)begin 
       tx.rdata = rdata_q;
       tx.rresp = rresp_q;
       tx.rlast = rlast;

       rdata_q.delete();
       rresp_q.delete();
       rd_txn++;

       r_txn = rd_aaq[tx.rid].pop_front();

       if(!$cast(whole_txn,r_txn.clone()))
         `uvm_fatal("SLV_MON","B channel: casting and cloning failed")
         else begin
             ap_for_sb.write(whole_txn); //sent to sb
             whole_txn.pro_print("SLV_MON:COLLECTED_READ_TXN");
//               `uvm_info("SLV_MON","-----------------------   SLAVE MONITOR COLLECTED READ TXN BELOW ------------------",UVM_NONE)
//               whole_txn.print();
             `uvm_info("SLV_MON","============================   TXN MONITORING OVER  ==================================",UVM_NONE)
             `uvm_info("SLV_MON",$sformatf("=================== RD-TXN MONITORING OVER  [%0d] times========================",rd_txn),UVM_NONE)
             end
         last_id = cur_id;
         beat_counter = 0;
     end //rlast
   end //forever
 endtask

endclass : axi_slave_monitor

`endif // AXI_SLAVE_MONITOR_SV
