module seq_fsm (
    input   DATA_CHAIN_PACKET held_packet,
    input   TIME n_count,
    input   logic timer_enable,
    input   logic timer_done,
    output  DATA_CHAIN_PACKET seq_n_packet,
    output  logic seq_n_clear,
    output  logic seq_n_timer_enable
);


    always_comb begin

        seq_n_packet                                                    =   held_packet;                  

        seq_n_packet.CONTROLLER_PACKET.overwritten_packet_type          =   `controller_packet_type;
        seq_n_packet.CONTROLLER_PACKET.count                            =   n_count;
        seq_n_packet.CONTROLLER_PACKET.reserved1                        =   '0;
        seq_n_packet.CONTROLLER_PACKET.reserved2                        =   '0;

        seq_n_clear                                                     =   1'b0;
        seq_n_timer_enable                                              =   timer_enable;

        case(held_packet.CONTROLLER_PACKET.state)


            `SEQ_START_STATE: begin
                if (held_packet.CONTROLLER_PACKET.reset_asserted) begin

                    seq_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                    seq_n_clear                                         =   1'b1;                     
                    seq_n_timer_enable                                  =   1'b0;
                    

                end else begin
                    
                    seq_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                    seq_n_packet.CONTROLLER_PACKET.state                =  `SEQ_CLEARED_STATE; 
                    seq_n_packet.CONTROLLER_PACKET.target               =  held_packet.CONTROLLER_PACKET.target;
                    seq_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b0;                                                                                                                                      
                    seq_n_packet.CONTROLLER_PACKET.memory_read          =  1'b1;
                    seq_n_packet.CONTROLLER_PACKET.memory_write         =  1'b0;            

                    seq_n_clear                                         =   1'b0;                    
                    seq_n_timer_enable                                  =   1'b0;
                        
                end

            end

            `SEQ_CLEARED_STATE: begin

                seq_n_packet.CONTROLLER_PACKET.done                     =   1'b0;
                seq_n_packet.CONTROLLER_PACKET.state                    =   `SEQ_PRE_READ_STATE; 
                seq_n_packet.CONTROLLER_PACKET.target                   =   held_packet.CONTROLLER_PACKET.target;
                seq_n_packet.CONTROLLER_PACKET.read_address             =   held_packet.CONTROLLER_PACKET.read_address + 1;
                seq_n_packet.CONTROLLER_PACKET.pe_read                  =   1'b1;
                seq_n_packet.CONTROLLER_PACKET.memory_write             =   1'b0;            

                seq_n_clear                                             =   1'b0;                    
                seq_n_timer_enable                                      =   1'b0;

            end

            `SEQ_PRE_READ_STATE: begin 

                seq_n_packet.CONTROLLER_PACKET.done                     =   1'b0;
                seq_n_packet.CONTROLLER_PACKET.target                   =   held_packet.CONTROLLER_PACKET.target;
                seq_n_packet.CONTROLLER_PACKET.state                    =   `SEQ_READ_STATE; 
                seq_n_packet.CONTROLLER_PACKET.memory_read              =   1'b1;
                seq_n_packet.CONTROLLER_PACKET.memory_write             =   1'b0;            
                seq_n_packet.CONTROLLER_PACKET.read_address             =   held_packet.CONTROLLER_PACKET.read_address + 1; // First read must go w/ current address.

                seq_n_clear                                             =   1'b0;
                seq_n_timer_enable                                      =   1'b1;
                
            end

            `SEQ_READ_STATE: begin // TIMER ON

                
                if (timer_done) begin // Leave READ_STATE
                        
                    seq_n_packet.CONTROLLER_PACKET.state                =   `SEQ_PRE_WRITE_STATE;
                    seq_n_packet.CONTROLLER_PACKET.target               =   '0;
                    seq_n_packet.CONTROLLER_PACKET.memory_read          =   1'b1;
                    seq_n_packet.CONTROLLER_PACKET.memory_write         =   1'b0;   
                    seq_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // Check Addressability of memory
                    
                    seq_n_timer_enable                                  =   1'b0; // writeback of sequential never times out (until memory pointer maxes out)

                end else begin // Stay in READ_STATE

                    seq_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; 
                    seq_n_timer_enable                                  =   1'b1;
                end

                seq_n_packet.CONTROLLER_PACKET.done                     =   1'b0;

                seq_n_clear                                             =   1'b0;

            end

            `SEQ_PRE_WRITE_STATE: begin // TIMER ON

                seq_n_packet.CONTROLLER_PACKET.state                    =   `SEQ_READ_AND_WRITE_STATE;
                seq_n_packet.CONTROLLER_PACKET.done                     =   1'b0;
                seq_n_packet.CONTROLLER_PACKET.memory_read              =   1'b1;
                seq_n_packet.CONTROLLER_PACKET.read_address             =   held_packet.CONTROLLER_PACKET.read_address + 1;
                seq_n_packet.CONTROLLER_PACKET.memory_write             =   1'b1;
                    
                seq_n_timer_enable                                      =   1'b0;
                seq_n_clear                                             =   1'b0;

            end

            `SEQ_READ_AND_WRITE_STATE: begin
                
                if(held_packet.CONTROLLER_PACKET.read_address   > (`MEMORY_SIZE - 1)) begin

                    seq_n_packet.CONTROLLER_PACKET.state                =   `SEQ_WRITE_STATE;
                    seq_n_packet.CONTROLLER_PACKET.target               =   held_packet.CONTROLLER_PACKET.seq_write_only_target;
                    seq_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // Check Addressability of memory
                    seq_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    seq_n_packet.CONTROLLER_PACKET.memory_read          =   1'b0;
                    seq_n_packet.CONTROLLER_PACKET.done                 =   1'b0;

                    seq_n_timer_enable                                  =   1'b1;

                end else begin

                    seq_n_packet.CONTROLLER_PACKET.read_address         =   held_packet.CONTROLLER_PACKET.read_address + 1; // Check Addressability of memory
                    seq_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    seq_n_packet.CONTROLLER_PACKET.done                 =   1'b0;
                    
                    seq_n_timer_enable                                  =  1'b0; // writeback of sequential never times out (until memory pointer maxes out)

                end

                seq_n_clear                                             =   1'b0;

            end

            `SEQ_WRITE_STATE: begin // TIMER ON    

                
                if (timer_done) begin // Stop condition of SEQ

                    seq_n_packet.CONTROLLER_PACKET.state                =   `SEQ_DONE_STATE;
                    seq_n_packet.CONTROLLER_PACKET.memory_read          =   1'd0;
                    seq_n_packet.CONTROLLER_PACKET.is_writeback         =   1'b0;
                    seq_n_packet.CONTROLLER_PACKET.memory_write         =   1'd0;            
                    seq_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    seq_n_packet.CONTROLLER_PACKET.done                 =   1'b1;

                    seq_n_clear                                         =   1'b0;
                    seq_n_timer_enable                                  =   1'b0;
                    
                end else begin

                    seq_n_packet.CONTROLLER_PACKET.write_address        =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    seq_n_packet.CONTROLLER_PACKET.pe_read              =   1'b0;
                    seq_n_packet.CONTROLLER_PACKET.done                 =   1'b0;

                    seq_n_clear         =   1'b0;
                    seq_n_timer_enable  =   1'b1;
                    
                end


            end

            `SEQ_DONE_STATE: begin

                seq_n_packet.CONTROLLER_PACKET.state                    =   `SEQ_DONE_STATE;
                seq_n_packet.CONTROLLER_PACKET.target                   =   '0;
                seq_n_packet.CONTROLLER_PACKET.is_writeback             =   1'b0;
                seq_n_packet.CONTROLLER_PACKET.memory_read              =   1'b0;
                seq_n_packet.CONTROLLER_PACKET.memory_write             =   1'b0;            
                seq_n_packet.CONTROLLER_PACKET.done                     =   1'b1;

                seq_n_clear                                             =   1'b0;
                seq_n_timer_enable                                      =   1'b0;

            end


        endcase

    end


endmodule



