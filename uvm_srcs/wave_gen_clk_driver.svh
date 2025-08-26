`ifndef WAVE_GEN_CLK_DRIVER
`define WAVE_GEN_CLK_DRIVER

class wave_gen_clk_driver extends uvm_driver #(wave_gen_clk_transaction);

	//////////////////////////////////////////////////////////////////////////////
	// Declaration of transaction item 
	//////////////////////////////////////////////////////////////////////////////
	// wave_gen_clk_transaction trans; existe a modo de buffer
	//////////////////////////////////////////////////////////////////////////////
	// Declaration of Virtual interface 
	//////////////////////////////////////////////////////////////////////////////
	virtual wave_gen_clk_interface vif;
	real         half_period=5; // Periodo inicial del reloj, se mantendrá hasta el primer cambio pero es necesario para que le llegue un reloj a todo el sistema 
	logic [31:0] prev_freq;
	logic [31:0] calc_freq;
	//////////////////////////////////////////////////////////////////////////////
	// Declaration of component utils to register with factory 
	//////////////////////////////////////////////////////////////////////////////
	`uvm_component_utils(wave_gen_clk_driver)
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
		if(!uvm_config_db#(virtual wave_gen_clk_interface)::get(this, "", "intf_clk", vif))
			`uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name(),".vif"});
	endfunction: build_phase
	//////////////////////////////////////////////////////////////////////////////
	// Method name : run_phase 
	// Description : Drive the transaction info to DUT
	//////////////////////////////////////////////////////////////////////////////
	virtual task run_phase(uvm_phase phase);

	
	vif.clk = 0;
	fork
		// Thread que genera el clock
		forever begin
			#(half_period) vif.clk = ~vif.clk; // cabe destacar que este es un reloj que va al doble de la frecuencia de lo que va el sClk del resto del sistema
		end
		  // Thread que actualiza frecuencia cuando llega un nuevo seq_item
		forever begin
			seq_item_port.get_next_item(req);
			if (req == null) begin
				`uvm_error("CLK_DRV", "Received null req from sequencer");
				continue;
			end
            half_period = (req.t_ps / 1000.0) / 2.0; // 1/1000 para ns y /2 para semiciclo 
            if(half_period<=1.25) begin // Condicional para impedir que el semiperiodo sea excesivamente corto 
                // Con valores aleatorizados no importa porque está de por sí limitado en los rangos, pero para valores fijos establezco el limite en 200MHz
                `uvm_info("CLK_DRV", $sformatf("Too high frequency (%d) , maximum allowed is 200MHz, autoset to 50MHz",1e9/(half_period*4) ), UVM_MEDIUM)
                half_period = 5;
            end
            
            calc_freq = 1e9/(half_period*4); // *2 para ciclo completo *2 para reloj del sistema
            
            
            vif.freq_hz = calc_freq;
       
            if(calc_freq != prev_freq) begin
			     `uvm_info("CLK_DRV", $sformatf("Set freq=%0d Hz, rand  t_ps= %d, half_period = %0.4f ",calc_freq, req.t_ps, half_period  ), UVM_MEDIUM) // No enteramente para debugging pero casi -- el paso minimo posible para frec aleatorizada es 10ps 
			end
	     
			seq_item_port.item_done();
			prev_freq=req.freq_hz;
		end
	join_none







	endtask : run_phase

endclass : wave_gen_clk_driver

`endif

