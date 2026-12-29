`ifndef _I2C_ENV
`define _I2C_ENV

class environment extends uvm_env;  
  `uvm_component_utils(environment)
  
  i2c_agent my_agent;
  // es podria crear scoreboard i2c_scoreboard scb;

  virtual dut_if dut_vif;
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
	
  function void build_phase(uvm_phase phase);
  super.build_phase(phase);

  my_agent = i2c_agent::type_id::create("my_agent", this);
  assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));
	
  //create other agents
  endfunction

  function void connect_phase(uvm_phase phase);
    //get interface from database 
    // my_agent.monitor.port.connect(scb.); si tens scoreboard
  endfunction

endclass : environment

`endif // _I2C_ENV