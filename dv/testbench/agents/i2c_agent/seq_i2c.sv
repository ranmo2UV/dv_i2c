`ifndef _I2C_SEQ
`define _I2C_SEQ

`include "transaction_i2c.sv"

class i2c_basic_seq extends uvm_sequence#(i2c_basic_tr);
  
  `uvm_object_utils(i2c_basic_seq)

  function new(string name = "i2c_basic_seq");
    super.new(name);
  endfunction : new

endclass : i2c_basic_seq

class i2c_read_seq extends i2c_basic_seq;
  

  `uvm_object_utils(i2c_read_seq)
  
  function new(string name = "i2c_read_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "i2c_read_seq created", UVM_LOW)
    `uvm_do_with(req, {req.read == 1;}) 
    
  endtask : body
endclass : i2c_read_seq

class i2c_write_seq extends uvm_sequence#(i2c_basic_tr);
  //data?
  
  `uvm_object_utils(i2c_write_seq)
  
  function new(string name = "i2c_write_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "i2c_write_seq created", UVM_LOW)
    `uvm_do_with(req, {req.read == 0;})
    
  endtask : body
endclass : i2c_write_seq

class i2c_rand_dev_addr_seq extends uvm_sequence#(i2c_basic_tr);
  //data?
  `uvm_object_utils(i2c_rand_dev_addr_seq)
  
  function new(string name = "i2c_rand_dev_addr_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "i2c_rand_dev_addr_seq created", UVM_LOW)
    `uvm_do(req)
  endtask : body
endclass : i2c_rand_dev_addr_seq


`endif // _I2C_SEQ
