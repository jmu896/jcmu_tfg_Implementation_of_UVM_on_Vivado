// No se usa en sistema final
`ifndef WAVE_GEN_OUT_DRIVER
`define WAVE_GEN_OUT_DRIVER

class wave_gen_out_driver extends uvm_driver #(wave_gen_out_transaction);
 
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of transaction item 
  //////////////////////////////////////////////////////////////////////////////
  wave_gen_out_transaction trans;
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of Virtual interface 
  //////////////////////////////////////////////////////////////////////////////
  virtual wave_gen_out_interface vif;
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of component utils to register with factory 
  //////////////////////////////////////////////////////////////////////////////
  `uvm_component_utils(wave_gen_out_driver)
  //uvm_analysis_port#(wave_gen_out_transaction) drv2sb_port;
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
     if(!uvm_config_db#(virtual wave_gen_out_interface)::get(this, "", "intf_out", vif))
       `uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
   // drv2sb_port = new("drv2sb_port", this);
  endfunction: build_phase
  //////////////////////////////////////////////////////////////////////////////
  // Method name : run_phase 
  // Description : Drive the transaction info to DUT
  //////////////////////////////////////////////////////////////////////////////
  virtual task run_phase(uvm_phase phase);
    reset();
    forever begin
    
    seq_item_port.get_next_item(req);
    drive();
   // `uvm_info(get_full_name(),$sformatf("TRANSACTION FROM DRIVER"),UVM_LOW);
   // req.print();
    @(vif.dr_cb);
    $cast(rsp,req.clone());
    rsp.set_id_info(req);
    //drv2sb_port.write(rsp);
    seq_item_port.item_done();
    seq_item_port.put(rsp);
     end
    
  endtask : run_phase
  //////////////////////////////////////////////////////////////////////////////
  // Method name : drive 
  // Description : Driving the dut inputs
  //////////////////////////////////////////////////////////////////////////////
  task drive();
//    wait(!vif.reset);
   // @(vif.dr_cb); // No parece ser necesario que espere a nada para volcar a vif
     vif.dr_cb.o_tready<=req.o_tready;

  endtask
  //////////////////////////////////////////////////////////////////////////////
  // Method name : reset 
  // Description : Driving the dut inputs
  //////////////////////////////////////////////////////////////////////////////
  task reset();
     vif.dr_cb.o_tready<=0;
  endtask

endclass : wave_gen_out_driver

`endif

