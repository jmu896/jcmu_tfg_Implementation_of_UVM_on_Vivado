// sin o_tready no hace falta, queda como ejemplo de manejo de SEQ en outport
class wave_gen_out_seq_set_ready extends wave_gen_out_basic_seq;

  `uvm_object_utils(wave_gen_out_seq_set_ready)

  function new(string name = "wave_gen_out_seq_set_ready");
    super.new(name);
  endfunction

  virtual task body();
    pre_body();
   for(int i=0;i<`NO_OF_TRANSACTIONS;i++) begin ///////// NUMERO DE TRANSACCIONES POR TEST
      req = wave_gen_out_transaction::type_id::create("req");
      start_item(req);
    if (cfg.use_random__o_tready) begin
        req.o_tready.rand_mode(1);
    end else begin
      req.o_tready.rand_mode(0);
      req.o_tready = 1;
    end
    assert(req.randomize());
        
      finish_item(req);
      get_response(rsp);
    end
  

    
  endtask
endclass