module datapath(
    
    // Inputs
    input logic clk, resetn, start, is_scan,
    input DATA_CHAIN_PACKET packet_in,

    // Outputs
    output DATA_CHAIN_PACKET packet_out
);

    //////////////////////////////////////
    //                                  //
    //  Declare Signals                 //
    //                                  //
    //////////////////////////////////////

    DATA_CHAIN_PACKET inter_packet;
    logic clear;
    logic writeback;

    logic [(`N*`SIZE)-1:0] result;

    logic memory_read_request, memory_write_request;
    MEMORY_ADDRESS read_address, write_address;

    logic pe_read_request;

    reg [(`N*`SIZE)-1:0] output_bank;
    


    // A Memory
        logic sram_a_ceb, sram_a_web;
        MEMORY_ADDRESS sram_a_address;
        logic [(`N*`SIZE)-1:0] sram_a_data_in, sram_a_data_out;
        logic [(`N*`SIZE)-1:0] pe_array_A_in;

    // B Memory
        logic sram_b_ceb, sram_b_web;
        MEMORY_ADDRESS sram_b_address;
        logic [(`N*`SIZE)-1:0] sram_b_data_in, sram_b_data_out;
        logic [(`N*`SIZE)-1:0] pe_array_B_in;

    // Result Memory
        logic sram_c_ceb, sram_c_web;
        MEMORY_ADDRESS sram_c_address;
        logic [(`N*`SIZE)-1:0] sram_c_data_in, sram_c_data_out;


    //////////////////////////////////////
    //                                  //
    //  Assign wires                    //
    //                                  //
    //////////////////////////////////////

        assign sram_a_ceb               =   ~(memory_read_request);
        assign sram_a_web               =   1'b1;
        assign sram_a_address           =   read_address;
        assign sram_a_data_in           =   '0;


        assign pe_array_A_in            =   (pe_read_request)   ?   sram_a_data_out
                                                                :   '0;



        assign sram_b_ceb               =   ~(memory_read_request);
        assign sram_b_web               =   1'b1;
        assign sram_b_address           =   read_address;
        assign sram_b_data_in           =   '0;
        

        assign pe_array_B_in            =   (pe_read_request)   ?   sram_b_data_out
                                                                :   '0;


        assign sram_c_ceb               =   ~(memory_write_request);
        assign sram_c_web               =   ~(memory_write_request);
        assign sram_c_address           =   write_address;
        assign sram_c_data_in           =   result;   



    //////////////////////////////////////
    //                                  //
    //  Declare Modules                 //
    //                                  //
    //////////////////////////////////////


    fake_mem #(.INIT_FILE("sram_a.hex")) sram_a(
        .clk(clk), 
        .resetn(resetn),
        .CEB(sram_a_ceb), 
        .WEB(sram_a_web),
        .A(sram_a_address), 
        .D(sram_a_data_in), 
        .Q(sram_a_data_out)
    );

    fake_mem #(.INIT_FILE("sram_b.hex")) sram_b(
        .clk(clk), 
        .resetn(resetn),
        .CEB(sram_b_ceb), 
        .WEB(sram_b_web),
        .A(sram_b_address), 
        .D(sram_b_data_in), 
        .Q(sram_b_data_out)
    );

    fake_mem #(.INIT_FILE("sram_c.hex")) sram_c(
        .clk(clk), 
        .resetn(resetn),
        .CEB(sram_c_ceb), 
        .WEB(sram_c_web),
        .A(sram_c_address), 
        .D(sram_c_data_in), 
        .Q(sram_c_data_out)
    );

    pe_array pe_array (
        // Inputs 
        .clk(clk),
        .clear(clear),
        .start(start),    
        .writeback(writeback),
        .is_scan(is_scan),                       // Shared by all PEs
        .packet_in(packet_in),            // Assume snaking from side to side
        .A_packed(pe_array_A_in),   // Left inputs
        .B_packed(pe_array_B_in),   // Top inputs
        // Outputs
        .packet_out(inter_packet),          // for N = odd this will be on the bottom right
        .result_packed(result)  // Assume bottom row gets result put into one packet word for memory
    );


    assign read_address     =   packet_out.CONTROLLER_PACKET.read_address;
    assign write_address    =   packet_out.CONTROLLER_PACKET.write_address;

    controller controller(
        // Inputs memory_read_request
        .clk(clk), 
        .resetn(resetn), 
        .is_scan(is_scan),
        .start(start),
        .packet_in(inter_packet), // comes from pe_array output
        // Outputs
        .clear(clear),
        .writeback(writeback), // goes to each ROW of the pe_array (turn on as necessary)
        .packet_out(packet_out), // idk where this goes
        .memory_read_request(memory_read_request),
        .memory_write_request(memory_write_request),
        .pe_read_request(pe_read_request)
    );

endmodule;



