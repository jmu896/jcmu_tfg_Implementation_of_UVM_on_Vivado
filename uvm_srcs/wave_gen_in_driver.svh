`ifndef WAVE_GEN_IN_DRIVER
`define WAVE_GEN_IN_DRIVER

class wave_gen_in_driver extends uvm_driver #(wave_gen_in_transaction);
 
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of transaction item 
  //////////////////////////////////////////////////////////////////////////////
  // wave_gen_in_transaction trans; // En caso de ser necesario guardar los valores del anterior item secuencia -> daría pie a simplificación de la secuencia 
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of Virtual interface 
  //////////////////////////////////////////////////////////////////////////////
  virtual wave_gen_in_interface vif;
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of component utils to register with factory 
  //////////////////////////////////////////////////////////////////////////////
  `uvm_component_utils(wave_gen_in_driver)
 // uvm_analysis_port#(wave_gen_in_transaction) drv2sb_port; // driver -> scoreboard
  //////////////////////////////////////////////////////////////////////////////
  // Method name : new 
  // Description : constructor 
  //////////////////////////////////////////////////////////////////////////////
  function new (string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new
  //////////////////////////////////////////////////////////////////////////////
  // Method name : build_phase 
  // Description : construct the components 
  //////////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     if(!uvm_config_db#(virtual wave_gen_in_interface)::get(this, "", "intf_in", vif))
       `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
  //  drv2sb_port = new("drv2sb_port", this);
  endfunction: build_phase
  //////////////////////////////////////////////////////////////////////////////
  // Method name : run_phase 
  // Description : Drive the transaction info to DUT
  //////////////////////////////////////////////////////////////////////////////
  virtual task run_phase(uvm_phase phase);
    // reset(); manejo reset desde secuencia y ya
    forever begin
        seq_item_port.get_next_item(req);
        drive();
        //`uvm_info(get_full_name(),$sformatf("TRANSACTION FROM DRIVER"),UVM_HIGH);
       // req.print();
        @(vif.dr_cb);
        $cast(rsp,req.clone());
        rsp.set_id_info(req);
      //  drv2sb_port.write(rsp);
        seq_item_port.item_done();
        seq_item_port.put(rsp);
     end
    
  endtask : run_phase
  //////////////////////////////////////////////////////////////////////////////
  // Method name : drive 
  // Description : Driving the dut inputs
  //////////////////////////////////////////////////////////////////////////////
  task drive();
     vif.dr_cb.reset<=req.reset;
     vif.dr_cb.sClk<=req.sClk;
     vif.dr_cb.vita_time<=req.vita_time;
     vif.dr_cb.vita_time_trigger<=req.vita_time_trigger;
     vif.dr_cb.len_PRI<=req.len_PRI;
     vif.dr_cb.duration_wave<=req.duration_wave;
     vif.dr_cb.type_wave<=req.type_wave;
     vif.dr_cb.sRun<=req.sRun;
     vif.dr_cb.f_signal<=req.f_signal;
     vif.dr_cb.f_sample<=req.f_sample;
     vif.dr_cb.bandwidth<=req.bandwidth;
     vif.dr_cb.t_ramp<=req.t_ramp;
     vif.dr_cb.gain_percent<=req.gain_percent;
  endtask
  //////////////////////////////////////////////////////////////////////////////
  // Method name : reset 
  // Description : Driving the dut inputs
  //////////////////////////////////////////////////////////////////////////////
endclass : wave_gen_in_driver

`endif

