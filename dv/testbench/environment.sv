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
  
	//create other agents
  endfunction

  function void connect_phase(uvm_phase phase);
    //get interface from database 
    // my_agent.monitor.port.connect(scb.); si tens scoreboard
  endfunction

endclass : environment
