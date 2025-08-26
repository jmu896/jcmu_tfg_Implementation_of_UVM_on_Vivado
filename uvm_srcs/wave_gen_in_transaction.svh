`ifndef WAVE_GEN_IN_TRANSACTION 
`define WAVE_GEN_IN_TRANSACTION

class wave_gen_in_transaction extends uvm_sequence_item;
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of wave generator input port transaction fields
  //////////////////////////////////////////////////////////////////////////////

bit 	reset;
bit	sClk; // Nunca aleatorio
bit	 [63:0] vita_time; // Nunca aleatorio
bit	 [63:0] vita_time_trigger; // Nunca aleatorio -> se aleatoriza en secuencia
rand bit	 [31:0] len_PRI;
rand bit	 [31:0] duration_wave;
rand bit   [2:0] type_wave;
bit	sRun;
rand bit    [31:0] f_signal;
bit         [31:0] f_sample; // Necesario hacer un rework para que sea manejable una frec de muestreo aleatoria.
rand bit    [31:0] bandwidth;
rand bit    [31:0] t_ramp;
rand bit    [7:0]  gain_percent;
 


  //////////////////////////////////////////////////////////////////////////////
  //Declaration of Utility and Field macros,
  //////////////////////////////////////////////////////////////////////////////
  `uvm_object_utils_begin(wave_gen_in_transaction)
    `uvm_field_int(reset,UVM_ALL_ON)
    `uvm_field_int(sClk,UVM_ALL_ON)
    `uvm_field_int(vita_time,UVM_ALL_ON)
    `uvm_field_int(vita_time_trigger,UVM_ALL_ON)
    `uvm_field_int(len_PRI,UVM_ALL_ON)
    `uvm_field_int(duration_wave,UVM_ALL_ON)
    `uvm_field_int(type_wave,UVM_ALL_ON)
    `uvm_field_int(sRun,UVM_ALL_ON)
    `uvm_field_int(f_signal,UVM_ALL_ON)
    `uvm_field_int(f_sample,UVM_ALL_ON)
    `uvm_field_int(bandwidth,UVM_ALL_ON)
    `uvm_field_int(t_ramp,UVM_ALL_ON)
    `uvm_field_int(gain_percent,UVM_ALL_ON)

  `uvm_object_utils_end
  //////////////////////////////////////////////////////////////////////////////
  //Constructor
  //////////////////////////////////////////////////////////////////////////////
  function new(string name = "wave_gen_in_transaction");
    super.new(name);
  endfunction
  //////////////////////////////////////////////////////////////////////////////
  // Declaration of Constraints
  //////////////////////////////////////////////////////////////////////////////

  constraint type_wave_c {type_wave inside {0,1,2}; }

  // lenPri condicional -----------------------------
    constraint lenPri_shortest { // sel=0
        len_PRI inside {[32'd1000:32'd2000]}; 
  }

  constraint lenPri_short { // sel=1
        len_PRI inside {[32'd2000:32'd12000]};      
  }

  constraint lenPri_med { // sel=2
      len_PRI inside {[32'd12000:32'd32000]};
  }
  //constraint duration_wave_fixed
 
  constraint duration_wave_shorterThan_lenPRI {

    duration_wave <= (len_PRI*9)/10; //90%
    duration_wave >= (len_PRI)/50; // 20%
    
    solve len_PRI before duration_wave;
  }	
  
  
    //bandwidth------------------------------------
  constraint bandwidth_fast {
      bandwidth inside {[32'd25_000_000:32'd50_000_000]}; // max 1/2 de la f_samp (nyquist)  100_000_000
  }
  constraint bandwidth_med {
    bandwidth inside {[32'd10_000_000:32'd25_000_000]};
  }
  constraint bandwidth_slow{
    bandwidth inside {[32'd1_000_000:32'd10_000_000]};
  }
  
  //---------------------------------------------
  //f_tono--------------------------------------
  constraint f_signal_fast {
    f_signal inside {[32'd25_000_000:32'd50_000_000]}; // 
  }
  constraint f_signal_med {
    f_signal inside {[32'd10_000_000:32'd25_000_000]};
  }
  constraint f_signal_slow{
    f_signal inside {[32'd1_000_000:32'd10_000_000]};
  }
  
  //--------------------------------------------
  

  
  //f_ramp--------------------------------------
  // su frecuencia real es dependiente de la frecuencia de muestreo --- margenes estimados a 50Mhz
  constraint t_ramp_fast {
      t_ramp inside {[32'd3:32'd16]}; 
  }
  constraint t_ramp_med {
    t_ramp inside {[32'd16:32'd500]};
  }
  constraint t_ramp_slow{
    t_ramp inside {[32'd500:32'd1_000]};
  }
  //--------------------------------------------


  //gain_percent
  // 

  constraint low_gain {
    gain_percent inside {[8'd10:8'd50]};
  }
  constraint mid_gain {
    gain_percent inside {[8'd50:8'd80]};
  }
  constraint out_of_bounds_gain {
    gain_percent inside {[8'd80:8'd120]}; // -- unicamente para buscar fallos.
  }

  //////////////////////////////////////////////////////////////////////////////
  // Method name : post_randomize();
  // Description : To display transaction info after randomization
  //////////////////////////////////////////////////////////////////////////////
  function void post_randomize(); 
                                    // como hook para mostrar valor randomizado.
  endfunction  
   

   
endclass


`endif
