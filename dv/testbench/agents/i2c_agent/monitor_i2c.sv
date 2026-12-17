`ifndef _I2C_MON
`define _I2C_MON

class i2c_monitor extends uvm_monitor;
  `uvm_component_utils(i2c_monitor)

  uvm_analysis_port #(i2c_basic_tr) port;
  virtual dut_if dut_vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    port = new("port", this);
  endfunction : build_phase
  
  function void connect_phase(uvm_phase phase);
    assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));  
  endfunction
  
  task run_phase(uvm_phase phase);
    fork
      forever begin 
        transaction_i2c tr = transaction_i2c::type_id::create("tr");
        @(negedge dut_vif.sclk); // start at low clock
        repeat(2) @(posedge dut_vif.sclk);
        
        repeat(7) begin
          tr.device_addr = tr.device_addr >> 1;
          tr.device_addr[7] = dut_vif.sdata;
          @(posedge dut_vif.sclk);
        end
        tr.read = dut_vif.sdata;
        repeat(2)@(posedge dut_vif.sclk);
        repeat(8) begin
          tr.addr = tr.addr >> 1;
          tr.addr[7] = dut_vif.sdata;
          @(posedge dut_vif.sclk);
        end
        @(posedge dut_vif.sclk);
        repeat(8) begin
          tr.data = tr.data >> 1;
          tr.data[7] = dut_vif.sdata;
          @(posedge dut_vif.sclk);
        end
        
        @(posedge dut_vif.sclk);
        port.write(tr);
        
      end
    join

  endtask : run_phase
  
endclass: i2c_monitor

`endif // _I2C_MON
