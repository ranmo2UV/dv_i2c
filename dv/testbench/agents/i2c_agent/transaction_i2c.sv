`ifndef _I2C_TR
`define _I2C_TR

class i2c_basic_tr extends uvm_sequence_item;
  byte device_addr = 1;

  rand byte unsigned addr;  //register address
  rand byte unsigned data;  //register value
  rand bit read;   //1: read; 0: write
  rand bit restart;//1:
  rand int unsigned period;  //clock period in ns

  constraint addr_c { 
    addr >= 0;
    addr <= 8;
  }

  constraint period_c { //between 10MHz & 1kHz
    period >= 100;
    period <= 1000000;
    // avoid truncating when the quarter is calculated 
    period % 4 == 0; 
  }

  `uvm_object_utils_begin(i2c_basic_tr)  
    `uvm_field_int(device_addr, UVM_ALL_ON)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(read, UVM_ALL_ON)
    `uvm_field_int(period, UVM_ALL_ON)
    `uvm_field_int(restart, UVM_ALL_ON)
  `uvm_object_utils_end
   
  function new(string name="i2c_basic_tr");
    super.new(name);
  endfunction

endclass : i2c_basic_tr

`endif // _I2C_TR