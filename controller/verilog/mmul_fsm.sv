`include "sys_defs.svh"

module mmul_fsm (
    input   DATA_CHAIN_PACKET held_packet,
    input   TIME n_count,
    input   logic timer_enable,
    input   logic timer_done,
    output  DATA_CHAIN_PACKET mmul_n_packet,
    output  logic mmul_n_clear,
    output  logic mmul_n_timer_enable
);



    always_comb begin 
        mmul_n_packet                                                   =   held_packet;                  

        mmul_n_packet.CONTROLLER_PACKET.overwritten_packet_type         =   `controller_packet_type;
        mmul_n_packet.CONTROLLER_PACKET.count                           =   n_count;
        mmul_n_packet.CONTROLLER_PACKET.reserved1                       =   '0;
        mmul_n_packet.CONTROLLER_PACKET.reserved2                       =   '0;

        mmul_n_clear                                                    =   1'b0;
        mmul_n_timer_enable                                             =   timer_enable;

        case(held_packet.CONTROLLER_PACKET.state)

            `MMUL_START_STATE: begin

                if (held_packet.CONTROLLER_PACKET.reset_asserted) begin

                    mmul_n_packet.CONTROLLER_PACKET.done                =   1'b0;
                    mmul_n_clear                                        =   1'b1;                     
                    mmul_n_timer_enable                                 =   1'b0;

                end else begin
                    if ((held_packet.CONTROLLER_PACKET.write_address > (`MEMORY_SIZE - `N)) 
                    || (held_packet.CONTROLLER_PACKET.read_address > (`MEMORY_SIZE - (2*`N-1)))) begin
                    
                        mmul_n_packet.CONTROLLER_PACKET.done            =   1'b1;
                        mmul_n_packet.CONTROLLER_PACKET.state           =   `MMUL_DONE_STATE; 
                        mmul_n_packet.CONTROLLER_PACKET.target          =   '0;
                        mmul_n_packet.CONTROLLER_PACKET.is_writeback    =   1'b0;   
                        mmul_n_packet.CONTROLLER_PACKET.memory_read     =   1'b0;
                        mmul_n_packet.CONTROLLER_PACKET.memory_write    =   1'b0;            

                        mmul_n_clear                                    =   1'b0;                    
                        mmul_n_timer_enable                             =   1'b0;

                    end else begin
                        mmul_n_packet.CONTROLLER_PACKET.done            =   1'b0;
                        mmul_n_packet.CONTROLLER_PACKET.state           =  `MMUL_CLEARED_STATE; 
                        mmul_n_packet.CONTROLLER_PACKET.target          =  '0;
                        mmul_n_packet.CONTROLLER_PACKET.is_writeback    =   1'b0;                                                                                                                                      
                        mmul_n_packet.CONTROLLER_PACKET.memory_read     =  1'b1;
                        mmul_n_packet.CONTROLLER_PACKET.memory_write    =  1'b0;            

                        mmul_n_clear                                    =   1'b0;                    
                        mmul_n_timer_enable                             =   1'b0;

                    end
                end
            end

            `MMUL_CLEARED_STATE: begin

                mmul_n_packet.CONTROLLER_PACKET.done                    =   1'b0;
                mmul_n_packet.CONTROLLER_PACKET.state                   =   `MMUL_PRE_READ_STATE; 
                mmul_n_packet.CONTROLLER_PACKET.target                  =   '0;
                mmul_n_packet.CONTROLLER_PACKET.memory_read             =   1'b1;
                mmul_n_packet.CONTROLLER_PACKET.read_address            =   held_packet.CONTROLLER_PACKET.read_address + 1;
                mmul_n_packet.CONTROLLER_PACKET.pe_read                 =   1'b1;
                mmul_n_packet.CONTROLLER_PACKET.memory_write            =   1'b0;            

                mmul_n_clear                                            =   1'b0;                    
                mmul_n_timer_enable                                     =   1'b0;

            end

            `MMUL_PRE_READ_STATE: begin 

                mmul_n_packet.CONTROLLER_PACKET.done                    =   1'b0;
                mmul_n_packet.CONTROLLER_PACKET.target                  =   (2*`N-4);
                mmul_n_packet.CONTROLLER_PACKET.state                   =   `MMUL_READ_STATE; 
                mmul_n_packet.CONTROLLER_PACKET.memory_read             =   1'b1;
                mmul_n_packet.CONTROLLER_PACKET.memory_write            =   1'b0;            
                mmul_n_packet.CONTROLLER_PACKET.read_address            =   held_packet.CONTROLLER_PACKET.read_address + 1; // First read must go w/ current address.

                mmul_n_clear                                            =   1'b0;
                mmul_n_timer_enable                                     =   1'b1;
                
            end

            `MMUL_READ_STATE: begin // TIMER ON

                if (timer_done) begin // Leave READ_STATE

                    mmul_n_packet.CONTROLLER_PACKET.state               =   `MMUL_EVALUATE_STATE;
                    mmul_n_packet.CONTROLLER_PACKET.target              =   (`N-1);
                    mmul_n_packet.CONTROLLER_PACKET.memory_read         =   1'b0;
                    mmul_n_packet.CONTROLLER_PACKET.read_address        =   held_packet.CONTROLLER_PACKET.read_address + 1;
                    
                    mmul_n_timer_enable                                 =   1'b0; 

                end else begin // Stay in READ_STATE

                    mmul_n_packet.CONTROLLER_PACKET.read_address        =   held_packet.CONTROLLER_PACKET.read_address + 1; 
                    
                    mmul_n_timer_enable                                 =   1'b1;

                end

                mmul_n_packet.CONTROLLER_PACKET.done                    =   1'b0;
               
                mmul_n_clear             =   1'b0;

            end

            `MMUL_EVALUATE_STATE: begin // TIMER ON

                if (timer_done) begin

                    mmul_n_packet.CONTROLLER_PACKET.state               =   `MMUL_PRE_WRITE_STATE; 
                    mmul_n_packet.CONTROLLER_PACKET.is_writeback        =   1'b1;  

                    mmul_n_timer_enable                                 =   1'b0;          

                end else begin
                    mmul_n_timer_enable                                 =   1'b1;

                end

                mmul_n_packet.CONTROLLER_PACKET.pe_read                 =   1'b0;
                mmul_n_packet.CONTROLLER_PACKET.done                    =   1'b0;
                
                mmul_n_clear                                            =   1'b0;

            end


            `MMUL_PRE_WRITE_STATE: begin

                mmul_n_packet.CONTROLLER_PACKET.state                   =   `MMUL_WRITE_STATE; 
                mmul_n_packet.CONTROLLER_PACKET.target                  =   (`N-1);
                mmul_n_packet.CONTROLLER_PACKET.is_writeback            =   1'b1;  
                mmul_n_packet.CONTROLLER_PACKET.memory_write            =   1'b1;  
                    
                mmul_n_timer_enable                                     =   1'b1;
                mmul_n_clear                                            =   1'b0;
            
            end

            `MMUL_WRITE_STATE: begin // TIMER ON    

                
                if (timer_done) begin

                    mmul_n_packet.CONTROLLER_PACKET.state               =   `MMUL_START_STATE;
                    mmul_n_packet.CONTROLLER_PACKET.target              =   0;
                    mmul_n_packet.CONTROLLER_PACKET.memory_read         =   1'd0;
                    mmul_n_packet.CONTROLLER_PACKET.memory_write        =   1'd0;
                    mmul_n_packet.CONTROLLER_PACKET.is_writeback        =   1'b0;            
                    mmul_n_packet.CONTROLLER_PACKET.write_address       =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    mmul_n_packet.CONTROLLER_PACKET.done                =   1'b0;

                    mmul_n_clear                                        =   1'b1;
                    mmul_n_timer_enable                                 =   1'b0;

                end else begin

                    mmul_n_packet.CONTROLLER_PACKET.write_address       =   held_packet.CONTROLLER_PACKET.write_address + 1;
                    mmul_n_packet.CONTROLLER_PACKET.pe_read             =   1'b0;
                    mmul_n_packet.CONTROLLER_PACKET.done                =   1'b0;

                    mmul_n_clear                                        =   1'b0;
                    mmul_n_timer_enable                                 =   1'b1;

                end


            end

            `MMUL_DONE_STATE: begin

                mmul_n_packet.CONTROLLER_PACKET.state                   =   `MMUL_DONE_STATE;
                mmul_n_packet.CONTROLLER_PACKET.target                  =   '0;
                mmul_n_packet.CONTROLLER_PACKET.is_writeback            =   1'b0;
                mmul_n_packet.CONTROLLER_PACKET.memory_read             =   1'b0;
                mmul_n_packet.CONTROLLER_PACKET.memory_write            =   1'b0;            
                mmul_n_packet.CONTROLLER_PACKET.done                    =   1'b1;

                mmul_n_clear                                            =   1'b0;
                mmul_n_timer_enable                                     =   1'b0;

            end


        endcase

    end





endmodule



