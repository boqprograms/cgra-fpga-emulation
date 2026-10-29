`include "sys_defs.svh"


// START = 0 //pe STOPPED

// START = 0 ISSCAN = 1 //PES ARE STILL STOPPED, BUT WE ARE CONFIGURING THEM
// START = 0 ISSCAN = 0 // in 1 cyle

// START = 1 PES RUNNING

module controller(
    input  logic clk, resetn, is_scan, start,
    input  DATA_CHAIN_PACKET packet_in, // comes from peArray output
    //output
    output logic clear,
    output logic writeback, // goes to each ROW of the peArray (turn on as necessary)
    output DATA_CHAIN_PACKET packet_out, 
    output logic memory_read_request, memory_write_request,
    output logic pe_read_request

);

    //////////////////////////////////////
    //                                  //
    //     Declare Signals              //
    //                                  //
    //////////////////////////////////////

    DATA_CHAIN_PACKET held_packet;
    DATA_CHAIN_PACKET mmul_n_packet, elem_n_packet, seq_n_packet;

    logic   mmul_n_clear, elem_n_clear, seq_n_clear;

    logic   timer_enable, timer_done;
    logic   mmul_n_timer_enable, elem_n_timer_enable, seq_n_timer_enable; 

    TIME    n_count;

    //////////////////////////////////////
    //                                  //
    //     Assign Outputs               //
    //                                  //
    //////////////////////////////////////


    assign writeback                =   held_packet.CONTROLLER_PACKET.is_writeback  &   start;

    assign packet_out               =   held_packet;
    assign memory_read_request      =   held_packet.CONTROLLER_PACKET.memory_read   &   start; // Data scan chain shouldn't be reading or writing to memory    
    assign memory_write_request     =   held_packet.CONTROLLER_PACKET.memory_write  &   start;

    assign pe_read_request          =   held_packet.CONTROLLER_PACKET.pe_read       &   start;


    //////////////////////////////////////////////////////
    //                                                  //
    //     Check IO else next packet else next state    //
    //                                                  //
    //////////////////////////////////////////////////////

    DATA_CHAIN_PACKET n_packet;
    logic n_clear;
    logic n_timer_enable;


    always_comb begin

        if (is_scan) begin 

            n_packet                                                    = packet_in;

            n_clear                                                     =  1'b0;
            n_timer_enable                                              =  1'b0;
            
        end else if (~start) begin

            n_packet                                                    =  held_packet;

            n_clear                                                     =  1'b0;
            n_timer_enable                                              =  1'b0;

        end else if (held_packet.CONTROLLER_PACKET.reset_asserted) begin 
            
            n_packet.CONTROLLER_PACKET.input_packet_type                =  held_packet.CONTROLLER_PACKET.input_packet_type;
            n_packet.CONTROLLER_PACKET.overwritten_packet_type          =  `controller_packet_type;
            n_packet.CONTROLLER_PACKET.done                             =  1'b0;
            n_packet.CONTROLLER_PACKET.reset_asserted                   =  1'b1;
            n_packet.CONTROLLER_PACKET.func_type                        =  `SEQ_FUNC;
            n_packet.CONTROLLER_PACKET.state                            =  `SEQ_START_STATE; 
            n_packet.CONTROLLER_PACKET.target                           =  '0; 
            n_packet.CONTROLLER_PACKET.seq_write_only_target            =  '0;
            n_packet.CONTROLLER_PACKET.count                            =  '0;
            n_packet.CONTROLLER_PACKET.is_writeback                     =  '0;
            n_packet.CONTROLLER_PACKET.reserved1                        =  '0;

            n_packet.CONTROLLER_PACKET.memory_write                     =  1'b0;            
            n_packet.CONTROLLER_PACKET.write_address                    =  `MEMORY_SIZE'd0;
            n_packet.CONTROLLER_PACKET.memory_read                      =  1'b0;
            n_packet.CONTROLLER_PACKET.read_address                     =  `MEMORY_SIZE'd0;
            n_packet.CONTROLLER_PACKET.pe_read                          =  1'b0;

            n_packet.CONTROLLER_PACKET.reserved2                        =  '0;

            n_clear                                                     =  1'b1;
            n_timer_enable                                              =  1'b0;

        end else begin  // go to next packet
            
            if (held_packet.CONTROLLER_PACKET.func_type == `MMUL_FUNC) begin

                n_packet                                            =  mmul_n_packet;
                n_clear                                             =  mmul_n_clear;
                n_timer_enable                                      =  mmul_n_timer_enable;

            end else if (held_packet.CONTROLLER_PACKET.func_type == `ELEMENT_FUNC) begin

                n_packet                                            =  elem_n_packet;
                n_clear                                             =  elem_n_clear;
                n_timer_enable                                      =  elem_n_timer_enable;

            end else begin // SEQ_FUNC

                n_packet                                            =  seq_n_packet;
                n_clear                                             =  seq_n_clear;
                n_timer_enable                                      =  seq_n_timer_enable;

            end

        end

    end

    // Scan tag holds its value during reset.
    always_ff @(posedge clk) begin
        if (resetn)
            held_packet.CONTROLLER_PACKET.input_packet_type <= n_packet.CONTROLLER_PACKET.input_packet_type;
    end

    always_ff @(posedge clk or negedge resetn) begin

       if (~resetn) begin
            
            held_packet.CONTROLLER_PACKET.overwritten_packet_type   <=  `controller_packet_type;
            held_packet.CONTROLLER_PACKET.done                      <=  1'b0;
            held_packet.CONTROLLER_PACKET.reset_asserted            <=  1'b1;
            held_packet.CONTROLLER_PACKET.func_type                 <=  `SEQ_FUNC;
            held_packet.CONTROLLER_PACKET.state                     <=  `SEQ_START_STATE; 
            held_packet.CONTROLLER_PACKET.target                    <=  '0; 
            held_packet.CONTROLLER_PACKET.seq_write_only_target     <=  '0;
            held_packet.CONTROLLER_PACKET.count                     <=  '0;
            held_packet.CONTROLLER_PACKET.is_writeback              <=  '0;
            held_packet.CONTROLLER_PACKET.reserved1                 <=  '0;

            held_packet.CONTROLLER_PACKET.memory_write              <=  1'b0;            
            held_packet.CONTROLLER_PACKET.write_address             <=  `MEMORY_SIZE'd0;
            held_packet.CONTROLLER_PACKET.memory_read               <=  1'b0;
            held_packet.CONTROLLER_PACKET.read_address              <=  `MEMORY_SIZE'd0;
            held_packet.CONTROLLER_PACKET.pe_read                   <=  1'b0;

            held_packet.CONTROLLER_PACKET.reserved2                 <=  '0;

            clear                                                   <=  1'b1;
            timer_enable                                            <=  1'b0;

        end else begin  // go to next packet
            
            held_packet[$bits(DATA_CHAIN_PACKET)-2:0] <= n_packet[$bits(DATA_CHAIN_PACKET)-2:0];
            
            clear                                                   <=  n_clear;
            timer_enable                                            <=  n_timer_enable;

        end

    end

    //////////////////////////////////////
    //                                  //
    //    MMUL, ELEM, SEQ FSM           //
    //                                  //
    //////////////////////////////////////

    mmul_fsm mmul_fsm_inst0 (
        .held_packet(held_packet),
        .n_count(n_count),
        .timer_enable(timer_enable),
        .timer_done(timer_done),
        .mmul_n_packet(mmul_n_packet),
        .mmul_n_clear(mmul_n_clear),
        .mmul_n_timer_enable(mmul_n_timer_enable)
    );

    elem_fsm elem_fsm_inst0 (
    .held_packet(held_packet),
    .n_count(n_count),
    .timer_enable(timer_enable),
    .timer_done(timer_done),
    .elem_n_packet(elem_n_packet),
    .elem_n_clear(elem_n_clear),
    .elem_n_timer_enable(elem_n_timer_enable)
    );

    seq_fsm seq_fsm_inst0 ( 
        .held_packet(held_packet),
        .n_count(n_count),
        .timer_enable(timer_enable),
        .timer_done(timer_done),
        .seq_n_packet(seq_n_packet),
        .seq_n_clear(seq_n_clear),
        .seq_n_timer_enable(seq_n_timer_enable)
    );


    //////////////////////////////////////
    //                                  //
    //     Create Timer                 //
    //                                  //
    //////////////////////////////////////

    // 0 indexed. Target of 3 means that 0 -> 1 -> 2 -> (DONE/0)
    timer timer( 
        .clk(clk),
        .target(held_packet.CONTROLLER_PACKET.target),
        .resetn(resetn),
        .enable(timer_enable),
        .next_count(n_count),
        .done(timer_done)
    );

endmodule




