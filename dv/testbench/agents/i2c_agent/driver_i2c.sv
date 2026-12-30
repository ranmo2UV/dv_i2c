`ifndef _I2C_DRV
`define _I2C_DRV

class i2c_driver extends uvm_driver #(i2c_basic_tr);
  //i2c_basic_tr req;
  
  logic[7:0] rd_byte;
  logic master_ack = 1, rcv_ack;

  `uvm_component_utils(i2c_driver)

  virtual dut_if dut_vif;
  // localparam int std_period_ns = 5000; // example at 200kHz
  int q_period_ns;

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
    dut_vif.reset_n   = 0;
    #(2*q_period_ns*1ns);      
    dut_vif.reset_n   = 0;


    forever begin
      seq_item_port.get_next_item(req);
      q_period_ns = req.period / 4;
      `uvm_info("SEQ",
      $sformatf("Seq generated is: Reg: %0d  Data: %0d  Read: %0d  Restart: %0d Period: %0d",
      req.addr, req.data, req.read, req.restart, req.period),UVM_MEDIUM)

      if(req.restart) begin
        set_start();
        set_addr(req.addr, req.read); // rd1wr0
        get_ack(rcv_ack);
        if(rcv_ack) `uvm_error("DRV","NACK device address")
        else `uvm_info("DRV","ACK device address",UVM_MEDIUM)
        
        dut_vif.sda_drive = 1;  //get the use of the data line
        repeat(5) begin
        #(q_period_ns*1ns)
        dut_vif.sda_val = 1;
        dut_vif.scl_val = 1;
        #(q_period_ns*1ns);
        dut_vif.scl_val = 0;
        #(2*q_period_ns*1ns);
        end
      dut_vif.sda_drive = 0;  //allow slave to set ACK

      end
      
      set_start();
      set_addr(req.addr, req.read); // rd1wr0
      get_ack(rcv_ack);
      if(rcv_ack) `uvm_error("DRV","NACK device address")
      else `uvm_info("DRV","ACK device address",UVM_MEDIUM)
      if(req.read) begin
        set_byte(req.addr);
        get_ack(rcv_ack);
        if(rcv_ack) begin
          `uvm_error("DRV","NACK register address for read operation")
        end else begin
          `uvm_info("DRV","ACK register address for read operation",UVM_MEDIUM)
          get_byte(rd_byte);
          set_ack(master_ack);
        end
        `uvm_info("DRV",$sformatf("data read in reg %0d is %0d", req.addr, rd_byte),UVM_MEDIUM)
      end else if(!req.read) begin
          set_byte(req.addr);
          get_ack(rcv_ack);
        if(rcv_ack) begin
          `uvm_error("DRV","NACK register address to write byte")
        end else begin
          `uvm_info("DRV","ACK register address for read operation",UVM_MEDIUM)
          set_byte(req.data);
          get_ack(rcv_ack);
          if(rcv_ack) begin
          `uvm_error("DRV","NACK data written")
          end else `uvm_info("DRV","ACK register address for read operation",UVM_MEDIUM)
          `uvm_info("DRV",$sformatf("Data written in reg %0d is %0d", req.addr, req.data),UVM_MEDIUM)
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
    #(2*q_period_ns*1ns);
    dut_vif.scl_val = 0; // end task pulling clk low
    
  endtask
        
  local task set_addr(logic[6:0] b, logic rd1wr0); // byte sent is 7 bits for addr + rdwr bit
    logic [7:0] byt = {b, rd1wr0};
    dut_vif.sda_drive = 1;  // get the use of the data line
    repeat(8) begin
      //wait(dut_vif.sclk === 1'b0);
      #(q_period_ns*1ns)
      dut_vif.sda_val = byt[7];
      byt = byt << 1;
      #(q_period_ns*1ns) 
      dut_vif.scl_val = 1;
      #(2*q_period_ns*1ns);
      dut_vif.scl_val = 0;

    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK
    
  endtask

  local task get_byte(output logic[7:0] b);	//we assume SCLK=0, toggle data in posedge
    dut_vif.sda_drive = 0;  //release the use of the data line
    repeat(8) begin
      #(2*q_period_ns*1ns);
      dut_vif.scl_val = 1;
      #(q_period_ns*1ns);
      b = b << 1;
      b[0] = dut_vif.sda_val;
      #(q_period_ns*1ns)
      dut_vif.scl_val = 0;
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK

  endtask

  local task set_byte(logic[7:0] b);	//we assume SCLK=0, toggle data in posedge
    dut_vif.sda_drive = 1;  //get the use of the data line
    repeat(8) begin
      
      #(q_period_ns*1ns)
      dut_vif.sda_val = b[7];
      b = b << 1;
      dut_vif.scl_val = 1;
      #(q_period_ns*1ns);
      dut_vif.scl_val = 0;
      #(2*q_period_ns*1ns);
      
    end
    dut_vif.sda_drive = 0;  //allow slave to set ACK

  endtask
  
  local task get_ack(output logic ack);
    dut_vif.sda_drive = 0;
    #(2*q_period_ns*1ns);
    dut_vif.scl_val = 1;
    #(q_period_ns*1ns);
    ack = dut_vif.sda_val;
    #(q_period_ns*1ns);
    dut_vif.scl_val = 0;
  endtask
        

  local task set_stop();
    #(q_period_ns*1ns);
    dut_vif.sda_val = 0;
    dut_vif.sda_drive = 1;
    #(q_period_ns*1ns);
    dut_vif.scl_val = 1;
    #(q_period_ns*1ns);
    dut_vif.sda_val = 1;
    #(q_period_ns*1ns);
    dut_vif.scl_val = 0;
    
  endtask
  
  local task set_ack(logic ack);
    #(q_period_ns*1ns);
    dut_vif.sda_drive = 1;
    dut_vif.sda_val = ack;
    #(q_period_ns*1ns);
    //wait(dut_vif.sdata === ack);
    dut_vif.scl_val = 1;
    #(2*q_period_ns*1ns);
    dut_vif.scl_val = 0;
    
  endtask
  
endclass: i2c_driver

`endif // _I2C_DRV
