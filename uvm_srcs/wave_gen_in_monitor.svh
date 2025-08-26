`ifndef WAVE_GEN_IN_MONITOR 
`define WAVE_GEN_IN_MONITOR


class wave_gen_in_monitor extends uvm_monitor;
 
  ///////////////////////////////////////////////////////////////////////////////
  // Declaration of Virtual interface
  ///////////////////////////////////////////////////////////////////////////////
  virtual wave_gen_in_interface vif;
  ///////////////////////////////////////////////////////////////////////////////
  // Declaration of Analysis ports and exports 
  ///////////////////////////////////////////////////////////////////////////////
  uvm_analysis_port #(wave_gen_in_transaction) mon2sb_port; // puerto de analisis a scoreboard
  ///////////////////////////////////////////////////////////////////////////////
  // Declaration of transaction item 
  ///////////////////////////////////////////////////////////////////////////////
  wave_gen_in_transaction act_trans;
  ///////////////////////////////////////////////////////////////////////////////
  // Declaration of component  utils 
  ///////////////////////////////////////////////////////////////////////////////
  `uvm_component_utils(wave_gen_in_monitor)
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : new 
  // Description : constructor
  ///////////////////////////////////////////////////////////////////////////////
  function new (string name, uvm_component parent);
    super.new(name, parent);
    act_trans = new();
    mon2sb_port = new("mon2sb_port", this); // termina de crear puerto
  endfunction : new
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : build_phase 
  // Description : construct the components
  ///////////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual wave_gen_in_interface)::get(this, "", "intf_in", vif))
       `uvm_fatal("NOVIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
  endfunction: build_phase
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : run_phase 
  // Description : Extract the info from DUT via interface 
  ///////////////////////////////////////////////////////////////////////////////
  virtual task run_phase(uvm_phase phase);
    forever begin
      collect_trans();
      mon2sb_port.write(act_trans);
    end
  endtask : run_phase
  ///////////////////////////////////////////////////////////////////////////////
  // Method name : collect_actual_trans 
  // Description : run task for collecting wave generation out transactions
  ///////////////////////////////////////////////////////////////////////////////
  task collect_trans();
    
    @(vif.rc_cb); // lee cada semiciclo del reloj para que capte todo el reloj
   
      act_trans.reset = vif.rc_cb.reset;
      act_trans.sClk = vif.rc_cb.sClk;
      act_trans.vita_time = vif.rc_cb.vita_time;
      act_trans.vita_time_trigger = vif.rc_cb.vita_time_trigger;
      act_trans.len_PRI = vif.rc_cb.len_PRI;
      act_trans.duration_wave = vif.rc_cb.duration_wave;
      act_trans.type_wave = vif.rc_cb.type_wave;
      act_trans.sRun = vif.rc_cb.sRun;
      act_trans.f_signal = vif.rc_cb.f_signal;
      act_trans.f_sample = vif.rc_cb.f_sample;
      act_trans.bandwidth = vif.rc_cb.bandwidth;
      act_trans.t_ramp = vif.rc_cb.t_ramp;
      act_trans.gain_percent = vif.rc_cb.gain_percent;
   // `uvm_info(get_full_name(),$sformatf("TRANSACTION FROM MONITOR"),UVM_LOW);
   //   act_trans.print();
  endtask

endclass : wave_gen_in_monitor

`endif
