`ifndef _I2C_SEQ
`define _I2C_SEQ

`include "transaction_i2c.sv"

class i2c_read_seq extends uvm_sequence#(i2c_basic_tr);
  
  int parameter device_addr=8'hA5;
  

  `uvm_object_utils(i2c_read_seq)
  
  function new(string name = "i2c_read_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "i2c_read_seq created", UVM_LOW)
    `uvm_do_with(req, {req.addr == device_addr; req.read = 1})
    set_start();
    set_addr(req.addr, 1); // rd1wr0
    get_ack(rcv_ack);
    if(rcv_ack != 0) `uvm_error("SEQ","Read sequence did not get addr ack");
    get_byte(rd_byte);
    if(rd_byte = null) `uvm_error("SEQ","null byte received")
    else `uvm_info("SEQ","$sformatf("Received byte is %0d", rd_byte)", UVM_MEDIUM)

  endtask : body
endclass : i2c_read_seq

class i2c_write_seq extends uvm_sequence#(i2c_basic_tr);
  //data?
  int parameter device_addr=8'hA5;

  `uvm_object_utils(i2c_write_seq)
  
  function new(string name = "i2c_write_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "i2c_write_seq created", UVM_LOW)
    `uvm_do_with(req, {req.addr == device_addr; req.read == 0})
    
  endtask : body
endclass : i2c_write_seq

class i2c_rand_addr_seq extends uvm_sequence#(i2c_basic_tr);
  //data?
  `uvm_object_utils(i2c_rand_addr_seq)
  
  function new(string name = "i2c_rand_addr_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "i2c_rand_addr_seq created", UVM_LOW)
    `uvm_do(req)
  endtask : body
endclass : i2c_rand_addr_seq

`endif // _I2C_SEQ
