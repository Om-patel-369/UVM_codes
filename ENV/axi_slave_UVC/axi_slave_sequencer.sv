// =============================================================================
// Company          : IndeEksha Digital Pvt. Ltd
// Author           : OM_PATEL
// Project Name     : axi_vip
// File Name        : axi_slave_sequencer.sv
// Creation Date    : 2026-10-14
// Standard Version : IEEE 1800-2017 SystemVerilog / UVM 1.2
// Description      : UVM sequencer skeleton for axi_slave UVC.
// -----------------------------------------------------------------------------
// Copyright (c) 2026 IndeEksha Digital Pvt. Ltd. All Rights Reserved.
// =============================================================================
`ifndef AXI_SLAVE_SEQUENCER_SV
`define AXI_SLAVE_SEQUENCER_SV

class axi_slave_sequencer extends uvm_sequencer #(axi_slave_seq_item);
axi_slave_agt_config cfg;
axi_slave_seq_item mem_txn_q[$];
uvm_analysis_imp#(axi_slave_seq_item,axi_slave_sequencer) seqr_imp;
uvm_analysis_port#(axi_slave_seq_item) ap_for_driver;


 bit [7:0] mem [bit [`ADDR_WIDTH-1:0]]; //LOCAL MEMORY

  `uvm_component_utils(axi_slave_sequencer)

  function new(string name = "axi_slave_sequencer", uvm_component parent = null);
    super.new(name, parent);
    seqr_imp = new("mon_to_seqr_imp",this);
    ap_for_driver = new("seqr_to_driver_ap",this);
  endfunction : new


  virtual function void write(axi_slave_seq_item tx); //recieved from SLV_MON
      mem_txn_q.push_back(tx);
  endfunction

  task run_phase(uvm_phase phase);
  int unsigned mem_op;
  forever begin
  memory_operations();
  mem_op++;
  `uvm_info("SLV_MEM/SEQR",$sformatf("[%0d]MEM operations done",mem_op),UVM_NONE)
  end
  endtask

  task memory_operations();
  axi_slave_seq_item mem_tx,rd_txn;
  bit [`ADDR_WIDTH-1:0] aligned_addr;
  bit [`ADDR_WIDTH-1:0] given_addr;
  bit [`ADDR_WIDTH-1:0] size_aligned_addr;
  longint unsigned beats,bus_bytes,bytes,total_bytes,start_boundary,end_boundary;

//  forever begin

  wait(mem_txn_q.size()>0);
  mem_tx = mem_txn_q.pop_front();

  if(mem_tx.w_r_bit == WRITE)begin
    beats = mem_tx.awlen+1;
    bus_bytes = `DATA_WIDTH/8;
    bytes = 2**mem_tx.awsize;
    given_addr = mem_tx.awaddr;
    aligned_addr = (given_addr/bus_bytes)*bus_bytes;
    size_aligned_addr = (given_addr/bytes)*bytes;


   case(mem_tx.awburst)

    FIXED : begin
         
           for(int i=0;i<beats;i++) begin
            for(int j=0;j<bus_bytes;j++) begin
                if(mem_tx.wstrb[i][j])begin 
                   mem[aligned_addr+j] = mem_tx.wdata[i][8*j+:8];
                end
             end
           end
          end //fixed ends

    INCR :begin

           for(int i=0;i<beats;i++) begin
              if(i>0)begin
                given_addr = (i==1) ? (size_aligned_addr + bytes) : (given_addr + bytes);
                aligned_addr = (given_addr/bus_bytes)*bus_bytes;
               end
                  
           for(int j=0;j<bus_bytes;j++) begin
              if(mem_tx.wstrb[i][j])begin 
                mem[aligned_addr+j] = mem_tx.wdata[i][8*j+:8];
               end
             end
           end
          end //incr ends

    WRAP : begin

    total_bytes = beats * bytes;
    start_boundary = (size_aligned_addr/total_bytes)*total_bytes;
    end_boundary = start_boundary + total_bytes;

            for(int i=0;i<beats;i++) begin
               if(i>0) begin 
                   if((given_addr+bytes) >= end_boundary)
                       given_addr = start_boundary;     
                   else
                       given_addr = given_addr+bytes;
                       aligned_addr = (given_addr/bus_bytes)*bus_bytes;
                 end


              for(int j=0;j<bus_bytes;j++) begin
                if(mem_tx.wstrb[i][j])begin 
                   mem[aligned_addr+j] = mem_tx.wdata[i][8*j +: 8];
                end
              end
            end
    end //wrap ends

    endcase 
    end //write ends here

    //============================== READ MEMORY LOGIC =======================================

    else begin //READ starts here
    bit [`ADDR_WIDTH-1:0] given_addr;
    bit [`ADDR_WIDTH-1:0] aligned_addr;
    bit [`ADDR_WIDTH-1:0] bus_aligned_addr;
    bit [`ADDR_WIDTH-1:0] byte_addr;
    bit [`DATA_WIDTH-1:0] rdata_beat; //single beat
    bit [`DATA_WIDTH-1:0] rdata_arr []; //array of all beats
    bit mem_hit;


    beats = int'(mem_tx.arlen+1);
    bus_bytes = `DATA_WIDTH/8;
    bytes = 2**mem_tx.arsize;

    given_addr = mem_tx.araddr;
    aligned_addr = (given_addr/bus_bytes)*bus_bytes;
    bus_aligned_addr = (given_addr/bytes)*bytes;
      
    rd_txn  = axi_slave_seq_item::type_id::create("memory_read_txn");
    rd_txn.rid = mem_tx.arid;
    rd_txn.araddr = mem_tx.araddr;
    rd_txn.arlen = mem_tx.arlen;
    rd_txn.arsize = mem_tx.arsize;
    rd_txn.arburst = mem_tx.arburst;

    case(mem_tx.arburst)

     FIXED : begin
       
      rdata_arr = new[beats]; //to save all beats

       for(int i=0 ; i < beats; i++)begin //on all beats
           rdata_beat = '0;

         for(int j=0; j < bus_bytes; j++)begin //on 4 bytes
             byte_addr = aligned_addr + j ;
            if( (byte_addr >=  given_addr) && (byte_addr < (bus_aligned_addr+bytes)) )begin
                if(mem.exists(byte_addr)) begin
                rdata_beat[8*j +: 8] = mem [aligned_addr+j];
                mem_hit=1;
                end 
                else
                    rdata_beat[8*j +: 8] = 8'b0;
            end
            else
                rdata_beat[8*j +: 8] = 8'b0;
         end
        rdata_arr [i] = rdata_beat;
       end
     end //fix ends here

    INCR : begin 
       
      rdata_arr = new[beats]; //to save all beats

       for(int i=0 ; i < beats; i++)begin //on all beats
           rdata_beat = '0;
           if(i>0) begin
               given_addr = (i==1) ? (bus_aligned_addr+bytes) : (given_addr+bytes);
               bus_aligned_addr = given_addr;
               aligned_addr = (given_addr/bus_bytes)*bus_bytes;
             end

         for(int j=0; j < bus_bytes; j++)begin //on 4 bytes
             byte_addr = aligned_addr+j;
            if( (byte_addr >=  given_addr) && (byte_addr < (bus_aligned_addr+bytes)))begin
                if(mem.exists(byte_addr))begin
                rdata_beat[8*j +: 8] = mem [byte_addr];
                mem_hit=1;
                end else
                 rdata_beat[8*j +: 8] = 8'b0;
            end else
                 rdata_beat[8*j +: 8] = 8'b0;
         end
        rdata_arr [i] = rdata_beat;
       end
     end //INCR ends here

    WRAP : begin

    total_bytes = beats * bytes;
    start_boundary = (bus_aligned_addr/total_bytes)*total_bytes;
    end_boundary = start_boundary + total_bytes;

    rdata_arr = new[beats]; //to save all beats
    

    for(int i=0;i<beats;i++) begin
       rdata_beat = '0;

      if(i>0) begin
        if((given_addr+bytes) >= end_boundary) given_addr = start_boundary;
        else given_addr = given_addr + bytes;
       bus_aligned_addr = given_addr;
       aligned_addr = (given_addr/bus_bytes)*bus_bytes;
      end

     for(int j=0;j<bus_bytes;j++) begin
         byte_addr = aligned_addr + j;
      if( (byte_addr >=  given_addr) && (byte_addr < (bus_aligned_addr+bytes)) )begin 
        if(mem.exists(byte_addr))begin
          rdata_beat[8*j +:8] = mem[aligned_addr+j];
          mem_hit=1;
          end
        else
          rdata_beat[8*j +:8] = 8'b0;
      end
       else
           rdata_beat[8*j +:8] = 8'b0;
     end

      rdata_arr [i] = rdata_beat;
    end // i loop ends here
    end //wrap ends here

    endcase
    
     rd_txn.rdata = rdata_arr;
     rd_txn.rresp = new[beats];
     for(int k=0;k<beats;k++) rd_txn.rresp [k] = OKAY;
     ap_for_driver.write(rd_txn); //sent to driver
     if(mem_hit)
     `uvm_info("SLV_MEM/SEQR","==============   RDATA sent from mem to driver   ==========",UVM_NONE)
     else
        `uvm_info("SLV_MEM/SEQR","==============   DEFAULT RDATA sent from mem to driver   ==========",UVM_NONE)    


   end //read ends here
  endtask //task ends here
endclass : axi_slave_sequencer

`endif // AXI_SLAVE_SEQUENCER_SV
