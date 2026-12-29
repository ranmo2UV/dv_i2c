`ifndef _I2C_TR
`define _I2C_TR

class i2c_basic_tr extends uvm_sequence_item;
  byte device_addr = 1;

  rand byte addr;  //register address
  rand byte data;  //register value
  rand bit read;   //1: read; 0: write
  rand byte unsigned freq;  //clock frequency

  constraint addr_c {
    addr >= 0;
    addr <= 8;
  }

  

  `uvm_object_utils_begin(i2c_basic_tr)  
    `uvm_field_int(device_addr, UVM_ALL_ON)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(read, UVM_ALL_ON)
    `uvm_field_int(freq, UVM_ALL_ON)
  `uvm_object_utils_end
   
  function new(string name="i2c_basic_tr");
    super.new(name);
  endfunction

endclass : i2c_basic_tr

`endif // _I2C_TR
