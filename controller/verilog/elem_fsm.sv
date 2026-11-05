`include "sys_defs.svh"


module elem_fsm (
    input   DATA_CHAIN_PACKET held_packet,
    input   TIME n_count,
    input   logic timer_enable,
    input   logic timer_done,
    output  DATA_CHAIN_PACKET elem_n_packet,
    output  logic elem_n_clear,
    output  logic elem_n_timer_enable
);



    always_comb begin

        elem_n_packet                                                   =   held_packet;                  

        elem_n_packet.CONTROLLER_PACKET.overwritten_packet_type         =   `controller_packet_type;
        elem_n_packet.CONTROLLER_PACKET.count                           =   n_count;
        elem_n_packet.CONTROLLER_PACKET.reserved1                       =   '0;
        elem_n_packet.CONTROLLER_PACKET.reserved2                       =   '0;
        
        elem_n_clear                                                    =   1'b0;
        elem_n_timer_enable                                             =   timer_enable;

        case(held_packet.CONTROLLER_PACKET.state)
            
            `ELEM_START_STATE: begin
                if (held_packet.CONTROLLER_PACKET.reset_asserted) begin

                    elem_n_packet.CONTROLLER_PACKET.done                =   1'b0;

                    elem_n_clear                                        =   1'b1;                     
                    elem_n_timer_enable                                 =   1'b0;

                end else begin

                    if  ((held_packet.CONTROLLER_PACKET.write_address > (`MEMORY_SIZE - `N)) 
                        || (held_packet.CONTROLLER_PACKET.read_address > (`MEMORY_SIZE - `N))) begin
            
                        elem_n_packet.CONTROLLER_PACKET.done            =   1'b1;
                        elem_n_packet.CONTROLLER_PACKET.state           =   `ELEM_DONE_STATE; 
                        elem_n_packet.CONTROLLER_PACKET.target          =   '0;
                        elem_n_packet.CONTROLLER_PACKET.is_writeback    =   1'b0;   
                        elem_n_packet.CONTROLLER_PACKET.memory_read     =   1'b0;
                        elem_n_packet.CONTROLLER_PACKET.memory_write    =   1'b0;            

                        elem_n_clear                                    =   1'b0;                    
                        elem_n_timer_enable                             =   1'b0;

                    end else begin
                    
                        elem_n_packet.CONTROLLER_PACKET.done            =   1'b0;
                        elem_n_packet.CONTROLLER_PACKET.state           =  `ELEM_CLEARED_STATE; 
                        elem_n_packet.CONTROLLER_PACKET.target          =  '0;
                        elem_n_packet.CONTROLLER_PACKET.is_writeback    =   1'b0;                                                                                                                                      
                        elem_n_packet.CONTROLLER_PACKET.memory_read     =  1'b1;
                        elem_n_packet.CONTROLLER_PACKET.memory_write    =  1'b0;            

                        elem_n_clear                                    =   1'b0;                    
                        elem_n_timer_enable                             =   1'b0;
                        
                    end
                end

            end

            `ELEM_CLEARED_STATE: begin

                elem_n_packet.CONTROLLER_PACKET.done                    =   1'b0;
                elem_n_packet.CONTROLLER_PACKET.state                   =   `ELEM_PRE_READ_STATE; 
                elem_n_packet.CONTROLLER_PACKET.target                  =   '0;
                elem_n_packet.CONTROLLER_PACKET.memory_read             =   1'b1;
                elem_n_packet.CONTROLLER_PACKET.read_address            =   held_packet.CONTROLLER_PACKET.read_address + 1;
                elem_n_packet.CONTROLLER_PACKET.pe_read                 =   1'b1;
                elem_n_packet.CONTROLLER_PACKET.memory_write            =   1'b0;            

                elem_n_clear                                            =   1'b0;                    
                elem_n_timer_enable                                     =   1'b0;

            end

            `ELEM_PRE_READ_STATE: begin 

                elem_n_packet.CONTROLLER_PACKET.done                    =   1'b0;
                elem_n_packet.CONTROLLER_PACKET.target                  =   (`N-3); // ELEMENT_FUNC
                elem_n_packet.CONTROLLER_PACKET.state                   =   `ELEM_READ_STATE; 
                elem_n_packet.CONTROLLER_PACKET.memory_read             =   1'b1;
                elem_n_packet.CONTROLLER_PACKET.memory_write            =   1'b0;            
                elem_n_packet.CONTROLLER_PACKET.read_address            =   held_packet.CONTROLLER_PACKET.read_address + 1; // First read must go w/ current address.

                elem_n_clear                                            =   1'b0;
                elem_n_timer_enable                                     =   1'b1;
                
            end

            `ELEM_READ_STATE: begin // TIMER ON

                if (timer_done) begin // Leave READ_STATE

                    elem_n_packet.CONTROLLER_PACKET.state               =   `ELEM_EVALUATE_STATE;
                    elem_n_packet.CONTROLLER_PACKET.memory_read         =   1'b0;
                    elem_n_packet.CONTROLLER_PACKET.is_writeback        =   1'b0;  
                    elem_n_packet.CONTROLLER_PACKET.memory_write        =   1'b0;            
                    elem_n_packet.CONTROLLER_PACKET.read_address        =   held_packet.CONTROLLER_PACKET.read_address + 1;
                    elem_n_packet.CONTROLLER_PACKET.target              =   1;
                    
                    elem_n_timer_enable                                 =   1'b1;

                end else begin // Stay in READ_STATE

                    elem_n_packet.CONTROLLER_PACKET.read_address        =   held_packet.CONTROLLER_PACKET.read_address + 1; 
                    
                    elem_n_timer_enable                                 =   1'b1;
               
                end

                elem_n_packet.CONTROLLER_PACKET.done                    =   1'b0;

                elem_n_clear                                            =   1'b0;

            end

            `ELEM_EVALUATE_STATE: begin // TIMER ON

                if (timer_done) begin

                    elem_n_packet.CONTROLLER_PACKET.state               =   `ELEM_PRE_WRITE_STATE;
                    elem_n_packet.CONTROLLER_PACKET.is_writeback        =   1'b1;  

                    elem_n_timer_enable                                 =   1'b0;

                end else begin
                    
                    elem_n_timer_enable                                 =   1'b1;

                end

                elem_n_packet.CONTROLLER_PACKET.pe_read                 =   1'b0;

                elem_n_clear                                            =   1'b0;

            end

            `ELEM_PRE_WRITE_STATE: begin

                elem_n_packet.CONTROLLER_PACKET.state                   =   `ELEM_WRITE_STATE;
                elem_n_packet.CONTROLLER_PACKET.target                  =   (`N-1);
                elem_n_packet.CONTROLLER_PACKET.is_writeback            =   1'b1;  
                elem_n_packet.CONTROLLER_PACKET.memory_write            =   1'b1;

                elem_n_timer_enable                                     =   1'b1;
                elem_n_clear                                            =   1'b0;

            end

            `ELEM_WRITE_STATE: begin // TIMER ON    

                
                if (timer_done) begin

                    elem_n_packet.CONTROLLER_PACKET.state               =   `ELEM_START_STATE;
                    elem_n_packet.CONTROLLER_PACKET.target              =   0;
                    elem_n_packet.CONTROLLER_PACKET.memory_read         =   1'd0;
                    elem_n_packet.CONTROLLER_PACKET.memory_write        =   1'd0;
                    elem_n_packet.CONTROLLER_PACKET.is_writeback        =   1'b0;            
                    elem_n_packet.CONTROLLER_PACKET.write_address       =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    elem_n_packet.CONTROLLER_PACKET.done                =   1'b0;

                    elem_n_clear                                        =   1'b1;
                    elem_n_timer_enable                                 =   1'b0;

                end else begin

                    elem_n_packet.CONTROLLER_PACKET.write_address       =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    elem_n_packet.CONTROLLER_PACKET.pe_read             =   1'b0;
                    elem_n_packet.CONTROLLER_PACKET.done                =   1'b0;

                    elem_n_clear                                        =   1'b0;
                    elem_n_timer_enable                                 =   1'b1;

                end


            end

            `ELEM_DONE_STATE: begin

                elem_n_packet.CONTROLLER_PACKET.state                   =   `ELEM_DONE_STATE;
                elem_n_packet.CONTROLLER_PACKET.target                  =   '0;
                elem_n_packet.CONTROLLER_PACKET.is_writeback            =   1'b0;
                elem_n_packet.CONTROLLER_PACKET.memory_read             =   1'b0;
                elem_n_packet.CONTROLLER_PACKET.memory_write            =   1'b0;            
                elem_n_packet.CONTROLLER_PACKET.done                    =   1'b1;
                
                elem_n_clear                                            =   1'b0;
                elem_n_timer_enable                                     =   1'b0;

            end

        endcase

    end




endmodule



