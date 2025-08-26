`ifndef WAVE_GEN_CLK_TRANSACTION 
`define WAVE_GEN_CLK_TRANSACTION

class wave_gen_clk_transaction extends uvm_sequence_item;


	rand logic [31:0] freq_hz; // dato a in_agent -- OBSOLETO
    rand logic [31:0] freq_step; // 
    
    rand logic [31:0] t_ps;
    rand logic [31:0] t_step;


	`uvm_object_utils_begin(wave_gen_clk_transaction)
	`uvm_field_int(freq_hz,UVM_ALL_ON)

	`uvm_field_int(t_ps,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name = "wave_gen_clk_transaction");
	super.new(name);
	endfunction
	//////////////////////////////////////////////////////////////////////////////
	// Declaration of Constraints
	//////////////////////////////////////////////////////////////////////////////

	//constraint freq_range { freq_hz inside {[1_000_000:100_000_000]}; } // rango total
	/* OBSOLETO
	constraint high_freq 		{ freq_step inside {[32'd75_00:32'd100_00]}; } 
	constraint mid_high_freq 	{ freq_step inside {[32'd50_00:32'd75_00]}; } 
	constraint mid_low_freq 	{ freq_step inside {[32'd25_00:32'd50_00]}; } 
	constraint low_freq 		{ freq_step inside {[32'd1_00:32'd25_00]}; } //1Mh - 25Mhz

	constraint accuracy         {freq_hz == freq_step*32'd10_000;};
*/
    // Remplanteo aleatorizando periodo en lugar de frecuencia 
//	constraint higher_freq      { t_step inside {[32'd312:32'd500]};} // 100Mhz ~160Mhz
	constraint high_freq 		{ t_step inside {[32'd500:32'd625]}; } // 5000ps - 6250 ps -> 200Mhz - 160Mhz ( reloj rapido) -> /2 -> 100Mhz - 80Mhz
	constraint mid_high_freq 	{ t_step inside {[32'd625 :32'd1000]}; } // 80Mhz 50Mhz
//	constraint mid_low_freq 	{ t_step inside {[32'd1000:32'd2000]}; } // 50Mhz 25Mhz
//	constraint low_freq 		{ t_step inside {[32'd2000:32'd5000]}; } // 25Mhz 10Mhz
    
    constraint accuracy         {t_ps == t_step*32'd10;}; // pasos de 10ps para asegurar que el error del reloj sea minimo () 
	function void post_randomize(); 
									// como hook para mostrar valor randomizado.
  endfunction  
   

   
endclass: wave_gen_clk_transaction;


`endif