// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_master_driver.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM driver skeleton for axi_master UVC: converts axi_master_seq_item into interface pin activity.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_MASTER_DRIVER_SV
`define AXI_MASTER_DRIVER_SV


class axi_master_driver extends uvm_driver #(axi_master_seq_item);

  `uvm_component_utils(axi_master_driver)

  virtual axi_master_if.DRV vif;
  axi_master_agt_config cfg;
  axi_master_seq_item aw_txn_q [$],w_txn_q [$],b_txn_q [$],ar_txn_q [$],r_txn_q [$] ;
  axi_master_seq_item txn;
  int unsigned got_txn_from_seqr;
  bit pipe_e;
  bit r_txn_done,w_txn_done;
  bit b_unlock;
  semaphore b_unlock_sem,r_unlock_sem;

  function new(string name = "axi_master_driver", uvm_component parent = null);
    super.new(name, parent);
    b_unlock_sem = new(0);
    r_unlock_sem = new(0);
  endfunction : new

  // ---------------------------------------------------------------------------
  // UVM Phases
  // ---------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(axi_master_agt_config)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal("NOCFG", "axi_master_agt_config not found in config_db")
    end
    vif = cfg.vif; //getting vif from CFG and assigning in driver's  vif handle
    pipe_e = cfg.pipeline_enabled; //recieve pipelinig configuration

    txn = axi_master_seq_item::type_id::create("drv_rec_tx");

  endfunction : build_phase
  
 //================================================  RUN PHASE =============================================
  virtual task run_phase(uvm_phase phase);
    forever begin
      wait (vif.areset_n === 1'b1);
      reset_signals();
//      @(vif.drv_cb);

      fork

        begin //thread 1 starts
         forever begin

         case (pipe_e)

            1 : begin //case 1 pipeline <<<<<
                 seq_item_port.get(txn);
                 got_txn_from_seqr++;
                 `uvm_info("MAS_DRV",$sformatf("\n--------------------   seq_item_port.get : got [%0d] txn from seqr (pipeline)  -------------------- \n",got_txn_from_seqr),UVM_NONE)
                 //txn.print(uvm_default_line_printer);
                 txn.pro_print("PIPELINED DRIVER: REC.TXN FROM SEQ/SEQR");

                  begin
                    axi_master_seq_item c_txn;
                    if(txn.w_r_bit==WRITE)begin
                    $cast(c_txn, txn.clone()); aw_txn_q.push_back(txn);
                    $cast(c_txn, txn.clone()); w_txn_q.push_back(txn);
                    $cast(c_txn, txn.clone()); b_txn_q.push_back(txn);
                    end
                    else begin
                    $cast(c_txn, txn.clone()); ar_txn_q.push_back(txn);
                    $cast(c_txn, txn.clone()); r_txn_q.push_back(txn);
                    end
                  end

                end //case 1

             0 : begin //case 0  non_pipeline <<<<<
                  seq_item_port.get_next_item(txn);
                  got_txn_from_seqr++;
                  `uvm_info("MAS_DRV",$sformatf("\n--------------------   seq_item_port.get : got [%0d] txn from seqr (non-pipeline)   -------------------- \n",got_txn_from_seqr),UVM_NONE)
                  txn.pro_print("NON_PIPELINE DRIVER: REC.TXN FROM SEQ/SEQR");

                  begin
                    axi_master_seq_item c_txn;
                    if(txn.w_r_bit==WRITE)begin
                    $cast(c_txn, txn.clone()); aw_txn_q.push_back(txn);
                    $cast(c_txn, txn.clone()); w_txn_q.push_back(txn);
//                  $cast(c_txn, txn.clone()); b_txn_q.push_back(txn);
                    w_txn_done=0;
                    end
                    else begin
                    $cast(c_txn, txn.clone()); ar_txn_q.push_back(txn);
//                  $cast(c_txn, txn.clone()); r_txn_q.push_back(txn);
                    r_txn_done = 0;
                    end
                  end
 
                  if(txn.w_r_bit==WRITE) begin
//                @(vif.drv_cb iff(vif.drv_cb.bvalid && vif.drv_cb.bready));
//                  @(vif.drv_cb iff vif.drv_cb.wlast);
//                  @(vif.drv_cb iff (vif.drv_cb.wvalid && vif.drv_cb.wready));
                   wait(w_txn_done==1);
                  `uvm_info("MAS_DRV",$sformatf("completing non pipeline [%0d]W_txn as B/R -HS done",got_txn_from_seqr),UVM_NONE)
                  seq_item_port.item_done();
                  end
                   else begin
//                       `uvm_info("MAS_DRV","BEFORE RLAST =========",UVM_NONE)
                     @(vif.drv_cb iff(vif.drv_cb.rlast));
                      `uvm_info("MAS_DRV","AT RLAST waiting for handshake",UVM_NONE)
                        wait(r_txn_done == 1);
//                      @(vif.drv_cb iff(vif.drv_cb.rlast && vif.drv_cb.rvalid && vif.drv_cb.rready));
                      `uvm_info("MAS_DRV",$sformatf("completing non pipeline [%0d]R_txn as B/R -HS done",got_txn_from_seqr),UVM_NONE)
                       seq_item_port.item_done();
                      end

//                  `uvm_info("MAS_DRV",$sformatf("completing non pipeline [%0d]txn as B/R -HS done",got_txn_from_seqr),UVM_NONE)
//                  seq_item_port.item_done();
                 end //case 0

             endcase
         end //forever
        end //thread 1 ends 
       
     aw_channel();
     w_channel();
     b_channel();
     ar_channel();
     r_channel();

        begin //thread 2 starts
          wait (vif.areset_n === 1'b0);
          reset_signals();
          `uvm_info("MAS_DRV","MID -reset asserted disabled fork threads",UVM_NONE)
        end  //thread 2 ends

      join_any
      `uvm_info("MAS_DRV","out of run_phase join any ???????????????????????",UVM_LOW)
      disable fork;
    end
  endtask : run_phase

  //-----------------------------------------------  5 channels task ----------------------------------------------------

  // ====================== AW =========================

 virtual task aw_channel();
 axi_master_seq_item drv_txn;
 int unsigned aw_counter;

 forever begin
 aw_counter++;
         
     wait(aw_txn_q.size>0);
     drv_txn = aw_txn_q.pop_front();
     `uvm_info("MAS_DRV",$sformatf("WELCOME back to AW channel [%0d]times",aw_counter),UVM_NONE)
     
     vif.drv_cb.awaddr   <= drv_txn.awaddr;
     vif.drv_cb.awlen    <= drv_txn.awlen;
     vif.drv_cb.awsize   <= drv_txn.awsize;
     vif.drv_cb.awburst  <= drv_txn.awburst;
     vif.drv_cb.awid     <= drv_txn.awid;
     vif.drv_cb.awvalid  <= 1;

     `uvm_info("MAS_DRV","AW channel: driving done",UVM_NONE)

     @(vif.drv_cb iff (vif.drv_cb.awready)); //wait for ready to go high, so we can lower valid
     `uvm_info("MAS_DRV","AW channel: valid ready handshake done",UVM_NONE)
      vif.drv_cb.awvalid <= 0;

     end
      `uvm_info("MAS_DRV","AW channel simulation stops here ???????????????????????????",UVM_NONE)
    endtask

 // ==========================  W  ===============================

 virtual task w_channel();
  axi_master_seq_item drv_txn;
  int unsigned w_counter;

 forever begin
  w_counter++;

//`uvm_info("MAS_DRV","W channel: waiting for queue to fill",UVM_NONE)

   wait(w_txn_q.size>0);    
   drv_txn = w_txn_q.pop_front();
   `uvm_info("MAS_DRV",$sformatf("WELCOME back to W channel [%0d]times",w_counter),UVM_NONE)
   b_unlock = 0;
   

   foreach(drv_txn.wdata[i])begin
   `uvm_info("MAS_DRV",$sformatf("W channel(in foreach loop) beat:%0d out of total size=%0d wdata=%0h",i,drv_txn.wdata.size(),drv_txn.wdata[i]),UVM_NONE)
      vif.drv_cb.wvalid <= 1;

      if(cfg.axi_version == AXI_3) vif.drv_cb.wid <= drv_txn.wid; 
      vif.drv_cb.wdata <= drv_txn.wdata[i];
      vif.drv_cb.wstrb <= drv_txn.wstrb[i];
//      vif.drv_cb.wlast <= (i == (drv_txn.wdata.size()-1)) ? 1'b1 : 1'b0;
      if(i == (drv_txn.wdata.size()-1)) begin
//          b_unlock_sem.put(1);
         vif.drv_cb.wlast <= 1'b1;
          @(vif.drv_cb iff (vif.drv_cb.wready));
          b_unlock_sem.put(1);
         `uvm_info("MAS_DRV",$sformatf("W channel: valid ready handshake done [i=%0d]",i),UVM_NONE)
           end
      else begin
         vif.drv_cb.wlast <= 1'b0;  
         @(vif.drv_cb iff (vif.drv_cb.wready));
         `uvm_info("MAS_DRV",$sformatf("W channel: valid ready handshake done [i=%0d]",i),UVM_NONE)
         end
       
      vif.drv_cb.wvalid <= 0;
      
   end //foreach ends here ,after burst driven,clear valid & wlast
    vif.drv_cb.wvalid <= 0;
    vif.drv_cb.wlast  <= 0;
    if(cfg.axi_version == AXI_3) vif.drv_cb.wid <= 'x;
//    b_unlock = 1; //starts b channel
//    b_unlock_sem.put(1);

    `uvm_info("MAS_DRV","======== W channel: out of foreach loop ===== ",UVM_NONE)
    end //forever loop ends here
  `uvm_info("MAS_DRV","W channel simulation stops here ???????????????",UVM_NONE)
endtask

 // ======================  B  ===================================

 virtual task b_channel();
  int unsigned b_count;
  axi_master_seq_item  b_resp_item,drv_txn;
  bit [`ID_WIDTH-1:0] got_bid;
  resp_t got_bresp;
 
 forever begin 
//`uvm_info("MAS_DRV","B channel: Waiting here -------------------------------------------",UVM_NONE)
 vif.drv_cb.bready <=1;//kept it always high

  b_unlock_sem.get(1); //unlock on wlast handshake
  b_count++;
  `uvm_info("MAS_DRV",$sformatf("B channel: Welcome back to B channel [%0d] times",b_count),UVM_NONE)
   @(vif.drv_cb iff vif.drv_cb.bvalid);
   `uvm_info("MAS_DRV","B channel: valid ready handshake done",UVM_NONE)

   got_bid   = vif.drv_cb.bid;
   got_bresp = resp_t'(vif.drv_cb.bresp);
  `uvm_info("B-MAS_DRV",$sformatf("===========  RESP = %s for BID =%0h ===========",got_bresp.name(),got_bid),UVM_NONE)
  
  if(pipe_e)begin //put_resp with same id
//      wait(b_txn_q.size>0);
      drv_txn = b_txn_q.pop_front();
      $cast(b_resp_item,drv_txn.clone());
      b_resp_item.set_id_info(drv_txn);
//         if(!vif.drv_cb.wlast)begin
//            @(vif.drv_cb);
            seq_item_port.put_response(b_resp_item);
//            vif.drv_cb.bready <=0;
//            end
//            else begin 
//              seq_item_port.put_response(b_resp_item);
//                end

   end
   else w_txn_done=1; //when non_pipeline,indicates write txn done
      
//  @(vif.drv_cb); vif.drv_cb.bready <=0;//lower on next edge,o/w non_pipeline done condition will not work
  `uvm_info("MAS_DRV",$sformatf("B channel:ends here [%0d] times -------------------------------------------",b_count),UVM_NONE)
  
 end
 `uvm_info("MAS_DRV","B channel simulation stops here ?????????????????",UVM_NONE)
endtask

 // ==============================  AR  ===================================

 virtual task ar_channel();
  axi_master_seq_item drv_txn;
  int unsigned ar_counter;

  forever begin
  ar_counter++;
  wait(ar_txn_q.size>0);
  `uvm_info("MAS_DRV",$sformatf("WELCOME back to AR channel [%0d]times",ar_counter),UVM_NONE)
    drv_txn = ar_txn_q.pop_front();

    `uvm_info("MAS_DRV"," AR channel: started driving",UVM_NONE)

     vif.drv_cb.araddr  <= drv_txn.araddr;
     vif.drv_cb.arlen   <= drv_txn.arlen;
     vif.drv_cb.arsize  <= drv_txn.arsize;
     vif.drv_cb.arburst <= drv_txn.arburst;
     vif.drv_cb.arid    <= drv_txn.arid;
     vif.drv_cb.arvalid <= 1;
     
     @(vif.drv_cb iff vif.drv_cb.arready); //wait for ready to go high, so we can lower valid
 //    r_unlock_sem.put(1);    
     `uvm_info("MAS_DRV","AR channel: valid ready handshake done",UVM_NONE)
     vif.drv_cb.arvalid <= 0;
  end
 endtask 
// =================================  R  ===================================

virtual task r_channel();
bit [`ID_WIDTH-1:0] got_id;
bit [`DATA_WIDTH-1:0] got_rdata;
resp_t got_rresp ;
bit got_rlast ;
axi_master_seq_item r_resp_item,drv_txn; 
 forever begin
 vif.drv_cb.rready <= 1; 
//r_unlock_sem.get(1);
  //always ready to recieve rdata and resp
  `uvm_info("MAS_DRV"," WELCOME back to R channel : rready kept high",UVM_NONE)

   @(vif.drv_cb iff vif.drv_cb.rvalid);
  `uvm_info("MAS_DRV","R channel: valid ready handshake done",UVM_NONE)

    got_id    = vif.drv_cb.rid;
    got_rdata = vif.drv_cb.rdata;
    got_rresp = resp_t'(vif.drv_cb.rresp);
    got_rlast = vif.drv_cb.rlast;
   `uvm_info("R-MAS_DRV",$sformatf("========== RID=%0h RLAST=%0b RDATA=%0h RRESP=%s ==============",got_id,got_rlast,got_rdata,got_rresp),UVM_NONE);
   
   if(got_rlast) begin
       `uvm_info("R-MAS_DRV",$sformatf("=========== IT WAS LAST BEAT of BURST, ID=%0h  ==============",got_id),UVM_NONE);         
     if(pipe_e)begin //put_resp with same id
      wait(r_txn_q.size>0);
      drv_txn = r_txn_q.pop_front();
      $cast(r_resp_item,drv_txn.clone());
      r_resp_item.set_id_info(drv_txn);
      seq_item_port.put_response(r_resp_item);
     end
     else r_txn_done = 1;//indicates txn complete for non_pipeline

   end//rlast
 end
endtask

   // ---------------------------------------------------------------------------
  // Protocol Driving & Reset
  // ---------------------------------------------------------------------------
/*virtual task drive_item();
forever begin
 
    if(txn.w_r_bit==WRITE)begin
     fork
      aw_channel();
      w_channel();
      b_channel();
     join
    end
     else begin
      fork
       ar_channel();
       r_channel();
      join
     end
end
endtask : drive_item*/


virtual function void reset_signals();
  vif.drv_cb.awvalid <= 0;
  vif.drv_cb.wvalid <= 0;
  vif.drv_cb.arvalid <= 0; 

  aw_txn_q.delete();
  w_txn_q.delete();
//  b_txn_q.delete();
  ar_txn_q.delete();
//  r_txn_q.delete();

endfunction : reset_signals
endclass : axi_master_driver

`endif // AXI_MASTER_DRIVER_SV
