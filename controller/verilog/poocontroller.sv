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
    output logic writeback [`N-1:0], // goes to each ROW of the peArray (turn on as necessary)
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
    DATA_CHAIN_PACKET fsm_n_packet;

    logic   n_clear;

    logic   timer_enable, timer_done;
    logic   n_timer_enable; 

    TIME    n_count;

    logic   error_detected;



    //////////////////////////////////////
    //                                  //
    //     Assign Outputs               //
    //                                  //
    //////////////////////////////////////


    generate
        for (genvar i = 0; i < `N; i++) begin
            assign writeback[i]     =   (held_packet.CONTROLLER_PACKET.is_writeback & held_packet.CONTROLLER_PACKET.writeback_rows[i]);
        end
    endgenerate

    assign packet_out               =   held_packet;
    assign memory_read_request      =   held_packet.CONTROLLER_PACKET.memory_read   &   start; // Data scan chain shouldn't be reading or writing to memory    
    assign memory_write_request     =   held_packet.CONTROLLER_PACKET.memory_write  &   start;

    assign pe_read_request          =   held_packet.CONTROLLER_PACKET.pe_read       &   start;



    //////////////////////////////////////
    //                                  //
    //     FSM                          //
    //                                  //
    //////////////////////////////////////

    always_comb begin

        fsm_n_packet                                            =   held_packet;                  

        fsm_n_packet.CONTROLLER_PACKET.overwritten_packet_type  =   `controller_packet_type;
        fsm_n_packet.CONTROLLER_PACKET.count                    =   n_count;
        fsm_n_packet.CONTROLLER_PACKET.reserved1                =   '0;
        fsm_n_packet.CONTROLLER_PACKET.reserved2                =   '0;
        // n_clear                                             =   1'b0;
        n_timer_enable                                      =   timer_enable;


        case(held_packet.CONTROLLER_PACKET.state)

            `START_STATE: begin
                if (held_packet.CONTROLLER_PACKET.reset_asserted) begin

                    fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                    n_clear                                             =   1'b1;                     
                    n_timer_enable                                      =   1'b0;
                    error_detected                                      =   1'b0;
                    

                end else begin

                    if  ((held_packet.CONTROLLER_PACKET.func_type == `MMUL_FUNC &&  ((held_packet.CONTROLLER_PACKET.write_address > (`MEMORY_SIZE - `N)) || (held_packet.CONTROLLER_PACKET.read_address > (`MEMORY_SIZE - (2*`N-1)))))
                        ||
                        (held_packet.CONTROLLER_PACKET.func_type == `ELEMENT_FUNC &&  ((held_packet.CONTROLLER_PACKET.write_address > (`MEMORY_SIZE - `N)) || (held_packet.CONTROLLER_PACKET.read_address > (`MEMORY_SIZE - `N))))
                    ) begin
                            fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b1;
                            fsm_n_packet.CONTROLLER_PACKET.state                =   `DONE_STATE; 
                            fsm_n_packet.CONTROLLER_PACKET.target               =   '0;
                            fsm_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b0;   
                            fsm_n_packet.CONTROLLER_PACKET.writeback_rows       =   `N'd0;
                            fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b0;
                            fsm_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;            

                            n_clear             =   1'b0;                    
                            n_timer_enable      =   1'b0;
                            error_detected      =   1'b0;

                    end else begin
                    
                        fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                        fsm_n_packet.CONTROLLER_PACKET.state                =  `CLEARED_STATE; 
                        fsm_n_packet.CONTROLLER_PACKET.target               =  (held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC)   ?   held_packet.CONTROLLER_PACKET.target
                                                                                                                                    :   '0;
                        fsm_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b0;                                                                                                                                      
                        fsm_n_packet.CONTROLLER_PACKET.writeback_rows       =  (held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC)   ?   held_packet.CONTROLLER_PACKET.writeback_rows
                                                                                                                                    :   {`N{1'b1}};
                        fsm_n_packet.CONTROLLER_PACKET.memory_read          =  1'b1;
                        fsm_n_packet.CONTROLLER_PACKET.memory_write         =  1'b0;            

                        n_clear             =   1'b0;                    
                        n_timer_enable      =   1'b0;
                        error_detected      =   1'b0;
                        
                    end
                end

            end

            `CLEARED_STATE: begin

                fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                fsm_n_packet.CONTROLLER_PACKET.state                =   `PRE_READ_STATE; 
                fsm_n_packet.CONTROLLER_PACKET.target               =   (held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC)   ?   held_packet.CONTROLLER_PACKET.target
                                                                                                                                    :   '0;
                fsm_n_packet.CONTROLLER_PACKET.writeback_rows       =   (held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC)   ?   held_packet.CONTROLLER_PACKET.writeback_rows
                                                                                                                                    :   {`N{1'b1}};
                fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b1;
                fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1;
                fsm_n_packet.CONTROLLER_PACKET.pe_read              =   1'b1;
                fsm_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;            

                n_clear             =   1'b0;                    
                n_timer_enable      =   1'b0;
                error_detected      =   1'b0;

            end

            `PRE_READ_STATE: begin 
                fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                fsm_n_packet.CONTROLLER_PACKET.target               =   (held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC)  ?   held_packet.CONTROLLER_PACKET.target
                                                                    :   (held_packet.CONTROLLER_PACKET.func_type == `MMUL_FUNC) ?   (2*`N-4)
                                                                                                                                :   (`N-3); // ELEMENT_FUNC
                fsm_n_packet.CONTROLLER_PACKET.state                =   `READ_STATE; 
                fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b1;
                fsm_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;            
                fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // First read must go w/ current address.


                n_clear         =   1'b0;
                n_timer_enable  =   1'b1;
                error_detected  =   1'b0;
                
            end

            `READ_STATE: begin // TIMER ON

                
                if (timer_done) begin // Leave READ_STATE

                    if (fsm_n_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC) begin
                        
                        fsm_n_packet.CONTROLLER_PACKET.state                =   `PRE_WRITE_STATE;
                        fsm_n_packet.CONTROLLER_PACKET.target               =   '0;
                        fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b1;
                        fsm_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;   
                        fsm_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b1;           
                        fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // Check Addressability of memory
                        n_timer_enable                                  =   1'b0; // writeback of sequential never times out (until memory pointer maxes out)

                    end else if (fsm_n_packet.CONTROLLER_PACKET.func_type == `MMUL_FUNC)begin

                        fsm_n_packet.CONTROLLER_PACKET.state                =   `PRE_WRITE_STATE;
                        fsm_n_packet.CONTROLLER_PACKET.target               =   (`N-1);
                        fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b0;
                        fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1;
                        n_timer_enable                                  =   1'b0; 

                    end else begin // Elemental Matrix Operation

                        fsm_n_packet.CONTROLLER_PACKET.state                =   `PRE_WRITE_STATE;
                        fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b0;
                        fsm_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b0;  
                        fsm_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;            
                        fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1;
                        fsm_n_packet.CONTROLLER_PACKET.target               =   1;
                        n_timer_enable                                  =   1'b1;

                    end

                end else begin // Stay in READ_STATE

                    fsm_n_packet.CONTROLLER_PACKET.read_address             =   held_packet.CONTROLLER_PACKET.read_address + 1; 
                    n_timer_enable                                      =   1'b1;
                end

                fsm_n_packet.CONTROLLER_PACKET.done                         =   1'b0;

                n_clear             =   1'b0;
                error_detected      =   1'b0;

            end

            `PRE_WRITE_STATE: begin // TIMER ON
                if (held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC) begin
                    fsm_n_packet.CONTROLLER_PACKET.state                    =   `READ_AND_WRITE_STATE;
                    fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b0;
                    fsm_n_packet.CONTROLLER_PACKET.memory_read              =   1'b1;
                    fsm_n_packet.CONTROLLER_PACKET.read_address             =   held_packet.CONTROLLER_PACKET.read_address + 1;
                    fsm_n_packet.CONTROLLER_PACKET.memory_write             =   1'b1;
                    error_detected                                      =   1'b0;
                    n_timer_enable                                      =   1'b0;
                end else if (held_packet.CONTROLLER_PACKET.func_type == `MMUL_FUNC) begin // MAT

                    if (timer_done) begin

                        fsm_n_packet.CONTROLLER_PACKET.state            =   `WRITE_STATE; 
                        fsm_n_packet.CONTROLLER_PACKET.target           =   (`N-1);
                        fsm_n_packet.CONTROLLER_PACKET.memory_read      =   1'b0;
                        fsm_n_packet.CONTROLLER_PACKET.is_writeback     =   1'b1;  
                        fsm_n_packet.CONTROLLER_PACKET.memory_write     =   1'b1;            

                    end 
                    fsm_n_packet.CONTROLLER_PACKET.pe_read                  =   1'b0;
                    fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b0;
                    error_detected      =   1'b0;
                    n_timer_enable      =   1'b1;
                end else begin // ELEMENT FUNC
                    if (timer_done) begin
                        fsm_n_packet.CONTROLLER_PACKET.state                    =   `WRITE_STATE;
                        fsm_n_packet.CONTROLLER_PACKET.target                   =   (`N-1);
                        fsm_n_packet.CONTROLLER_PACKET.is_writeback             =   1'b1;  
                        fsm_n_packet.CONTROLLER_PACKET.memory_write             =   1'b1;            
                        n_timer_enable                                      =   1'b1;
                    end
                    fsm_n_packet.CONTROLLER_PACKET.pe_read                  =   1'b0;
                    error_detected                                      =   1'b0;
                    n_timer_enable                                      =   1'b1;
                end

                n_clear         =   1'b0;

            end

            `READ_AND_WRITE_STATE: begin
                if (held_packet.CONTROLLER_PACKET.func_type == `MMUL_FUNC || held_packet.CONTROLLER_PACKET.func_type == `ELEMENT_FUNC) begin // error state. MAT functions should never be here

                    fsm_n_packet.CONTROLLER_PACKET.state                    =   `DONE_STATE;
                    fsm_n_packet.CONTROLLER_PACKET.is_writeback             =   1'b0;  
                    fsm_n_packet.CONTROLLER_PACKET.memory_read              =   1'b0;
                    fsm_n_packet.CONTROLLER_PACKET.memory_write             =   1'b0;         
                    fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b1;
                    error_detected                                      =   1'b1;
                    n_timer_enable  =   1'b0;

                end else begin // SEQ_FUNC

                    if(held_packet.CONTROLLER_PACKET.read_address      > (`MEMORY_SIZE - 1)) begin

                        fsm_n_packet.CONTROLLER_PACKET.state                =   `WRITE_STATE;
                        fsm_n_packet.CONTROLLER_PACKET.target               =   held_packet.CONTROLLER_PACKET.seq_write_only_target;
                        fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // Check Addressability of memory
                        fsm_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                        fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b0;
                        fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                        n_timer_enable  =   1'b1;

                    end else begin

                        fsm_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // Check Addressability of memory
                        fsm_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                        fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b0;
                        n_timer_enable  =  1'b0; // writeback of sequential never times out (until memory pointer maxes out)

                    end

                    error_detected  =   1'b0;

                end

                n_clear     =       1'b0;
            end

            `WRITE_STATE: begin // TIMER ON    

                
                if (timer_done && held_packet.CONTROLLER_PACKET.func_type != `SEQ_FUNC) begin

                    fsm_n_packet.CONTROLLER_PACKET.state                    =   `START_STATE;
                    fsm_n_packet.CONTROLLER_PACKET.target                   =   0;
                    fsm_n_packet.CONTROLLER_PACKET.memory_read              =   1'd0;
                    fsm_n_packet.CONTROLLER_PACKET.memory_write             =   1'd0;
                    fsm_n_packet.CONTROLLER_PACKET.is_writeback             =   1'b0;            
                    fsm_n_packet.CONTROLLER_PACKET.write_address            =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b0;

                    n_clear         =   1'b1;
                    n_timer_enable  =   1'b0;

                end else if (timer_done && held_packet.CONTROLLER_PACKET.func_type == `SEQ_FUNC) begin // Stop condition of SEQ

                        fsm_n_packet.CONTROLLER_PACKET.state                    =   `DONE_STATE;
                        fsm_n_packet.CONTROLLER_PACKET.memory_read              =   1'd0;
                        fsm_n_packet.CONTROLLER_PACKET.is_writeback             =   1'b0;
                        fsm_n_packet.CONTROLLER_PACKET.memory_write             =   1'd0;            
                        fsm_n_packet.CONTROLLER_PACKET.write_address            =   held_packet.CONTROLLER_PACKET.write_address + 1;
                        fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b1;
                        n_clear                                             =   1'b0;
                        n_timer_enable                                      =   1'b0;
                    
                end else begin

                    fsm_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    fsm_n_packet.CONTROLLER_PACKET.pe_read              =   1'b0;
                    fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                    n_clear         =   1'b0;
                    n_timer_enable  =   1'b1;
                end


                error_detected      =   1'b0;


            end


            `DONE_STATE: begin
                fsm_n_packet.CONTROLLER_PACKET.state                    =   `DONE_STATE;
                fsm_n_packet.CONTROLLER_PACKET.target                   =   '0;
                fsm_n_packet.CONTROLLER_PACKET.is_writeback             =   1'b0;
                fsm_n_packet.CONTROLLER_PACKET.writeback_rows           =   `N'd0;
                fsm_n_packet.CONTROLLER_PACKET.memory_read              =   1'b0;
                fsm_n_packet.CONTROLLER_PACKET.memory_write             =   1'b0;            
                fsm_n_packet.CONTROLLER_PACKET.done                     =   1'b1;
                n_clear         =   1'b0;
                n_timer_enable  =   1'b0;
                error_detected     =   1'b0;

            end


            default: begin 
                fsm_n_packet.CONTROLLER_PACKET.state                =   `DONE_STATE; 
                fsm_n_packet.CONTROLLER_PACKET.target               =   '0; 
                fsm_n_packet.CONTROLLER_PACKET.memory_read          =   1'b0;
                fsm_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;            
                fsm_n_packet.CONTROLLER_PACKET.read_address         =   `MEMORY_SIZE'd0;
                fsm_n_packet.CONTROLLER_PACKET.write_address        =   `MEMORY_SIZE'd0;
                fsm_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b0;
                fsm_n_packet.CONTROLLER_PACKET.done                 =   1'b1;
                n_clear             =   1'b1;
                n_timer_enable      =   1'b0;
                error_detected      =   1'b1;
            end

        endcase

    end



    //////////////////////////////////////////////////////
    //                                                  //
    //     Check IO else next packet else next state    //
    //                                                  //
    //////////////////////////////////////////////////////


    DATA_CHAIN_PACKET n_packet;
    logic n_clear_resolved;
    logic n_timer_enable_resolved;


    always_comb begin


        if (is_scan) begin  // if is_scan: transfer PE packet, don't clear PEs, reset & disable timers
            // transfer packet
            // Dont clear PEs
            // Reset & disable timers

            n_packet = packet_in;

            n_clear_resolved           =  1'b0;
            n_timer_enable_resolved    =  1'b0;
            
        end else if (~start) begin
            n_packet     =  held_packet;

            n_clear_resolved           =  1'b0;
            n_timer_enable_resolved    =  1'b0;

        end else if (held_packet.CONTROLLER_PACKET.reset_asserted) begin // if reset go to IDLE state, clear PEs, reset & disable timers, reset memory pointers
            // Reset controller packet
            // Clear PEs
            // Reset and disable timer
            // Reset to idle func in clear state
            
            n_packet.CONTROLLER_PACKET.input_packet_type         =  held_packet.CONTROLLER_PACKET.input_packet_type;
            n_packet.CONTROLLER_PACKET.overwritten_packet_type   =  `controller_packet_type;
            n_packet.CONTROLLER_PACKET.done                      =  1'b0;
            n_packet.CONTROLLER_PACKET.reset_asserted            =  1'b1;
            n_packet.CONTROLLER_PACKET.error_asserted            =  1'b0;
            n_packet.CONTROLLER_PACKET.func_type                 =  `SEQ_FUNC;
            n_packet.CONTROLLER_PACKET.state                     =  `START_STATE; 
            n_packet.CONTROLLER_PACKET.target                    =  '0; 
            n_packet.CONTROLLER_PACKET.seq_write_only_target     =  '0;
            n_packet.CONTROLLER_PACKET.count                     =  '0;
            n_packet.CONTROLLER_PACKET.is_writeback              =  '0;
            n_packet.CONTROLLER_PACKET.writeback_rows            =  '0;
            n_packet.CONTROLLER_PACKET.reserved1                 =  '0;

            n_packet.CONTROLLER_PACKET.memory_write              =  1'b0;            
            n_packet.CONTROLLER_PACKET.write_address             =  `MEMORY_SIZE'd0;
            n_packet.CONTROLLER_PACKET.memory_read               =  1'b0;
            n_packet.CONTROLLER_PACKET.read_address              =  `MEMORY_SIZE'd0;
            n_packet.CONTROLLER_PACKET.pe_read                   =  1'b0;

            n_packet.CONTROLLER_PACKET.reserved2                 =  '0;

            n_clear_resolved               =  1'b0;
            n_timer_enable_resolved        =  1'b0;

        end else if (error_detected || held_packet.CONTROLLER_PACKET.error_asserted) begin
            
            n_packet.CONTROLLER_PACKET.input_packet_type           =  held_packet.CONTROLLER_PACKET.input_packet_type;
            n_packet.CONTROLLER_PACKET.overwritten_packet_type     =  `controller_packet_type;
            n_packet.CONTROLLER_PACKET.done                        =  1'b1;
            n_packet.CONTROLLER_PACKET.reset_asserted              =  1'b0;
            n_packet.CONTROLLER_PACKET.error_asserted              =  1'b1;
            n_packet.CONTROLLER_PACKET.func_type                   =  held_packet.CONTROLLER_PACKET.func_type;
            n_packet.CONTROLLER_PACKET.state                       =  `DONE_STATE; 
            n_packet.CONTROLLER_PACKET.target                      =  '0; 
            n_packet.CONTROLLER_PACKET.seq_write_only_target       =  '0;
            n_packet.CONTROLLER_PACKET.count                       =  '0;
            n_packet.CONTROLLER_PACKET.is_writeback                =  1'b0;
            n_packet.CONTROLLER_PACKET.writeback_rows              =  '0;
            n_packet.CONTROLLER_PACKET.reserved1                   =  '0;

            n_packet.CONTROLLER_PACKET.memory_write                =  1'b0;            
            n_packet.CONTROLLER_PACKET.write_address               =  held_packet.CONTROLLER_PACKET.write_address;
            n_packet.CONTROLLER_PACKET.memory_read                 =  1'b0;
            n_packet.CONTROLLER_PACKET.read_address                =  held_packet.CONTROLLER_PACKET.read_address;
            n_packet.CONTROLLER_PACKET.pe_read                     =  1'b0;

            n_packet.CONTROLLER_PACKET.reserved2                   =  '0;

            n_clear_resolved               =  1'b0;
            n_timer_enable_resolved        =  1'b0;
            
        end else begin  // go to next packet
            
            n_packet =  fsm_n_packet;
            
            n_clear_resolved           =  n_clear;
            n_timer_enable_resolved    =  n_timer_enable;

        end

    end




    always_ff @(posedge clk or negedge resetn) begin

       if (~resetn) begin // if reset go to IDLE state, clear PEs, reset & disable timers, reset memory pointers
            // Reset controller packet
            // Clear PEs
            // Reset and disable timer
            // Reset to idle func in clear state
            
            held_packet.CONTROLLER_PACKET.input_packet_type         <=  held_packet.CONTROLLER_PACKET.input_packet_type;
            held_packet.CONTROLLER_PACKET.overwritten_packet_type   <=  `controller_packet_type;
            held_packet.CONTROLLER_PACKET.done                      <=  1'b0;
            held_packet.CONTROLLER_PACKET.reset_asserted            <=  1'b1;
            held_packet.CONTROLLER_PACKET.error_asserted            <=  1'b0;
            held_packet.CONTROLLER_PACKET.func_type                 <=  `SEQ_FUNC;
            held_packet.CONTROLLER_PACKET.state                     <=  `START_STATE; 
            held_packet.CONTROLLER_PACKET.target                    <=  '0; 
            held_packet.CONTROLLER_PACKET.seq_write_only_target     <=  '0;
            held_packet.CONTROLLER_PACKET.count                     <=  '0;
            held_packet.CONTROLLER_PACKET.is_writeback              <=  '0;
            held_packet.CONTROLLER_PACKET.writeback_rows            <=  '0;
            held_packet.CONTROLLER_PACKET.reserved1                 <=  '0;

            held_packet.CONTROLLER_PACKET.memory_write              <=  1'b0;            
            held_packet.CONTROLLER_PACKET.write_address             <=  `MEMORY_SIZE'd0;
            held_packet.CONTROLLER_PACKET.memory_read               <=  1'b0;
            held_packet.CONTROLLER_PACKET.read_address              <=  `MEMORY_SIZE'd0;
            held_packet.CONTROLLER_PACKET.pe_read                   <=  1'b0;

            held_packet.CONTROLLER_PACKET.reserved2                 <=  '0;

            clear               <=  1'b1;
            timer_enable        <=  1'b0;

        end else begin  // go to next packet
            
            held_packet <=  n_packet;
            
            clear           <=  n_clear_resolved;
            timer_enable    <=  n_timer_enable_resolved;

        end

    end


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







