`ifndef _I2C_DRV
`define _I2C_DRV

class i2c_driver extends uvm_driver #(i2c_basic_tr);
  //i2c_basic_tr req;
  
  logic[7:0] rd_byte;
  logic master_ack = 0, rcv_ack;

  `uvm_component_utils(i2c_driver)

  virtual dut_if dut_vif;
  localparam int period_ns = 5000; // example at 200kHz

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
  super.build_phase(phase);

  endfunction : build_phase
  
  function void connect_phase(uvm_phase phase);
    assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));  
  endfunction

  task run_phase(uvm_phase phase);
    //...
    dut_vif.scl_drive = 1;
    dut_vif.scl_val   = 1; 
    dut_vif.sda_drive = 1; 
    dut_vif.sda_val   = 1; 
    #(period_ns*1ns);      


    forever begin
      seq_item_port.get_next_item(req);
      set_start();
      set_addr(req.addr, req.read); // rd1wr0
      get_ack(rcv_ack);
      if(rcv_ack) `uvm_error("DRV","Read sequence did not get addr ack");
      
      if(req.read) begin
        set_byte(req.addr);
        get_ack(rcv_ack);
        if(rcv_ack) begin
          `uvm_info("DRV","no ack received from read address byte",UVM_MEDIUM)
        end else begin
          get_byte(rd_byte);
          if(rd_byte === 8'hxx) begin
            `uvm_info("DRV",$sformatf("null data received from dut in reg %0d", req.addr),UVM_MEDIUM)
            set_ack(!master_ack);
          end else set_ack(master_ack);
        end
        `uvm_info("DRV",$sformatf("data read in reg %0d is %0d", req.addr, rd_byte),UVM_MEDIUM)
      end else if(!req.read) begin
          set_byte(req.addr);
          get_ack(rcv_ack);
        if(rcv_ack) begin
          `uvm_info("DRV","no ack received from read address byte",UVM_MEDIUM)
        end else begin
          set_byte(req.data);
          get_ack(rcv_ack);
          if(rcv_ack) begin
          `uvm_info("DRV","no ack received from read address byte",UVM_MEDIUM)
          end
          `uvm_info("DRV",$sformatf("data written in reg %0d is %0d", req.addr, req.data),UVM_MEDIUM)
        end
          
      end

        set_stop();
      seq_item_port.item_done();
    end
  endtask : run_phase
  
  local task set_start();
    dut_vif.sda_drive = 1;
    dut_vif.scl_val = 1;
    dut_vif.sda_val = 0;
    #(period_ns*1ns);
    dut_vif.scl_val = 0;
    #(period_ns*1ns);
  endtask
        
    local task set_addr(logic[6:0] b, logic rd1wr0); // byte sent is 7 bits for addr + rdwr bit
    logic [7:0] byt = {b, rd1wr0};
    dut_vif.sda_drive = 1;  //get the use of the data line
    repeat(8) begin
      //wait(dut_vif.sclk === 1'b0);
      dut_vif.sda_val = byt[7];
      byt = byt << 1; 
      dut_vif.scl_val = 1;
      #(period_ns*1ns);
      dut_vif.scl_val = 0;
      #(period_ns*1ns);
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK
    
  endtask

  local task get_byte(output logic[7:0] b);	//we assume SCLK=0, toggle data in posedge
    dut_vif.sda_drive = 0;  //get the use of the data line
    repeat(8) begin
      dut_vif.scl_val = 1;
      #(period_ns*1ns);
      b = b << 1;
      b[0] = dut_vif.sda_val;
      //wait(dut_vif.sdata === b[0]);
      dut_vif.scl_val = 0;
      #(period_ns*1ns);
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK

  endtask

  local task set_byte(logic[7:0] b);	//we assume SCLK=0, toggle data in posedge
    dut_vif.sda_drive = 1;  //get the use of the data line
    repeat(8) begin
      //wait (dut_vif.sclk === 0);
      dut_vif.sda_val = b[7];
      b = b << 1;
      //wait (dut_vif.sdata === b[7]);
      dut_vif.scl_val = 1;
      #(period_ns*1ns);
      dut_vif.scl_val = 0;
      #(period_ns*1ns);
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK

  endtask
  
  local task get_ack(output logic ack);
    dut_vif.sda_drive = 0;
    dut_vif.scl_val = 1;
    //wait(dut_vif.scl_val === 1'b1);
    ack = dut_vif.sda_val; 
    if(ack) `uvm_error("DRV","no ACK received");
    #(period_ns*1ns);
    dut_vif.scl_val = 0;
    #(period_ns*1ns);
  endtask
        

  local task set_stop();
    dut_vif.sda_drive = 1;
    dut_vif.sda_val = 0;
    dut_vif.scl_val = 1;
    dut_vif.sda_val = 1;
    #(period_ns*1ns);
    dut_vif.scl_val = 0;
    #(period_ns*1ns);
  endtask
  
  local task set_ack(logic ack);
    dut_vif.sda_drive = 1;
    dut_vif.sda_val = ack;
    //wait(dut_vif.sdata === ack);
    dut_vif.scl_val = 1;
    #(period_ns*1ns);
    dut_vif.scl_val = 0;
    #(period_ns*1ns);
  endtask
  
endclass: i2c_driver

`endif // _I2C_DRV
