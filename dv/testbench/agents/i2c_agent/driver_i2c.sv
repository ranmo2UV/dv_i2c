`ifndef _I2C_DRV
`define _I2C_DRV

class i2c_driver extends uvm_driver #(i2c_basic_tr);
  //i2c_basic_tr req;
  
  logic[7:0] rd_byte;
  logic send_ack = 0, rcv_ack;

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

    forever begin
      seq_item_port.get_next_item(req);
      set_start();
      set_addr(req.addr, req.read); // rd1wr0
      get_ack(rcv_ack);
      if(!rcv_ack) `uvm_error("SEQ","Read sequence did not get addr ack");
      if(req.read) begin
      get_byte(rd_byte);
      
      
      end

      
      
      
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
    logic [7:0] = b << 1 | rd1wr0;
    dut_vif.sda_drive = 1;  //get the use of the data line
    repeat(8) begin
      dut_vif.sda_val = b[7];
      b = b << 1;
      dut_vif.scl_val = 1;
      #(period_ns*1ns);
      dut_vif.scl_val = 0;
      #(period_ns*1ns);
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK
    
  endtask

  local task get_byte(logic[7:0] b);	//we assume SCLK=0, toggle data in posedge
    dut_vif.sda_drive = 0;  //get the use of the data line
    repeat(8) begin
      dut_vif.scl_val = 1;
      #(period_ns*1ns);
      b = b << 1;
      b[0] = dut_vif.sda_val;
      dut_vif.scl_val = 0;
      #(period_ns*1ns);
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK

  endtask

  local task set_byte(logic[7:0] b);	//we assume SCLK=0, toggle data in posedge
    dut_vif.sda_drive = 1;  //get the use of the data line
    repeat(8) begin
      dut_vif.sda_val = b[7];
      b = b << 1;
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
    if(dut_vif.sda_val != 0) `uvm_error("DRV","no ACK received");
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
  
  local task set_ack(logic ack = 1);
    dut_vif.sda_drive = 1;
    dut_vif.sda = 0;
    dut_vif.scl_val = 1;
    #(period_ns*1ns);
    dut_vif.scl_val = 0;
    #(period_ns*1ns);
  endtask
  
endclass: i2c_driver

`endif // _I2C_DRV
