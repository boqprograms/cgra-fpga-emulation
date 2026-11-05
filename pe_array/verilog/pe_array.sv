`include "sys_defs.svh"

// IMPORTANT: Assuming matrix A comes in on the left and matrix B comes from the top

module pe_array (
    // Default Inputs
    input logic clk,
    input logic clear,
    input logic start,

    // Inputs from controller
    input logic writeback,
    input logic is_scan,                       // Shared by all PEs
    input DATA_CHAIN_PACKET packet_in,            // Assume snaking from side to side

    // Inputs from SRAM
    input  [(`N*`SIZE)-1:0] A_packed,   // Left inputs
    input  [(`N*`SIZE)-1:0] B_packed,   // Top inputs

    // Output of Config
    output DATA_CHAIN_PACKET packet_out,          // for N = odd this will be on the bottom right

    // Output of array
    output logic [(`N*`SIZE)-1:0] result_packed // Assume bottom row gets result put into one packet word for memory
);

    DATA A [`N-1:0];
    DATA B [`N-1:0];
    DATA result [`N-1:0];
    logic [(`N*`SIZE)-1:0] result_packed_n;

    generate
        for (genvar i = 0; i < `N; i++) begin
            
            assign A[`N-1-i]                            =   A_packed[`SIZE*i +: `SIZE];
            assign B[`N-1-i]                            =   B_packed[`SIZE*i +: `SIZE];
            assign result_packed_n[i*(`SIZE) +: `SIZE]    =   result[i];               
        end
    endgenerate


    //////////////////////////////////////
    //                                  //
    //      Create necessary busses     //
    //                                  //
    //////////////////////////////////////
    
    DATA_CHAIN_PACKET scan_in   [`N-1:0] [`N-1:0]; // INPUT packet for the [row] [col] PE
    DATA_CHAIN_PACKET scan_out  [`N-1:0] [`N-1:0]; // OUTPUT packet for the [row] [col] PE (gets assigned into scan_in data)

    // PE Data Wires

    
    DATA a_in   [`N-1:0] [`N-1:0];
    DATA b_in   [`N-1:0] [`N-1:0];

    DATA north_in   [`N-1:0] [`N-1:0];
    DATA east_in    [`N-1:0] [`N-1:0];
    DATA south_in   [`N-1:0] [`N-1:0];
    DATA west_in    [`N-1:0] [`N-1:0];

    DATA pe_result  [`N-1:0] [`N-1:0];



    //////////////////////////////////////
    //                                  //
    //      PE Array Input Handling     //
    //                                  //
    //////////////////////////////////////

    always_comb begin

        scan_in [0] [0] = packet_in;            // Scan in packet for first PE comes from outside array

        for(int row = 0; row < `N; row++) begin
            for(int col = 0; col < `N; col++) begin

                a_in [row] [col] = (col == 0)   ?       A[row]
                                                :       scan_out[row][col-1].PE_PACKET.selected_a; 

                b_in [row] [col] = (row == 0)   ?       B[col]
                                                :       scan_out[row-1][col].PE_PACKET.selected_b;   


                north_in [row] [col] =      (row == 0)  ?       B[col]
                                                        :       pe_result [row-1] [col];
                
                east_in [row] [col] = (col == (`N-1))   ?       `SIZE'd0
                                                        :       pe_result [row] [col+1];

                south_in [row] [col] = (row == (`N-1))  ?       `SIZE'd0
                                                        :       pe_result [row+1] [col];

                west_in [row] [col] = (col == 0)        ?       A[row]
                                                        :       pe_result [row] [col-1];


            end 
        end
    end



    //////////////////////////////////////
    //                                  //
    //      PE Array Generation         //
    //                                  //
    //////////////////////////////////////

    generate
        for (genvar row = 0; row < `N; row++) begin : row_gen
            for (genvar col = 0; col < `N; col++) begin : col_gen

                pe pe_inst(
                    // PE GENERAL INPUTS
                    .clk            (clk),
                    .clear          (clear),
                    .writeback      (writeback),
                    .is_scan        (is_scan),
                    .start           (start),

                    // PE DIRECTIONS
                    .a_in           (a_in [row] [col]),
                    .b_in           (b_in [row] [col]),
                    .north_in       (north_in [row] [col]),
                    .east_in        (east_in [row] [col]),
                    .south_in       (south_in [row] [col]),
                    .west_in        (west_in [row] [col]),

                    // PE PACKETS
                    .packet_in      (scan_in [row] [col]),
                    .packet_out     (scan_out [row] [col]),

                    // OUTPUT
                    .result         (pe_result [row] [col])
                );
            end
        end

    endgenerate


    //////////////////////////////////////
    //                                  //
    //      PE Array Output Handling    //
    //                                  //
    //////////////////////////////////////

    
    generate
        for (genvar i = 0; i < `N; i++) begin
            assign result [`N-1-i] = pe_result [`N-1] [i]; 
        end
    endgenerate

    always_comb begin
        for (int row = 0; row < `N; row++) begin
            for (int col = 0; col < `N; col++) begin

                // Scan Chain Snake
                if ((`N % 2) == 0) begin
                    if ((row == `N-1) && (col == 0)) // bottom left, scan_out goes out of array
                        packet_out = scan_out [row] [col];
                    else if ((row % 2 == 0) && (col == `N-1)) // even row, rightmost element (move down)
                        scan_in[row+1][col] = scan_out [row] [col];
                    else if ((row % 2 == 0) && (col != `N-1)) // even row, move right
                        scan_in[row][col+1] = scan_out [row] [col];
                    else if ((row % 2 == 1) && (col == 0)) // odd row, leftmost element (move down)
                        scan_in[row+1][col] = scan_out [row] [col];
                    else    // odd row, move left
                        scan_in[row][col-1] = scan_out [row] [col];
                end else begin
                    if ((row == `N-1) && (col == `N-1))  // bottom right, scan_out goes out of array
                        packet_out = scan_out [row] [col];
                    else if ((row % 2 == 0) && (col == `N-1))  // even row, rightmost element (move down)
                        scan_in[row+1][col] = scan_out [row] [col];
                    else if ((row % 2 == 0) && (col != `N-1))  // even row, move right
                        scan_in[row][col+1] = scan_out [row] [col];
                    else if ((row % 2 == 1) && (col == 0))  // odd row, leftmost element (move down)
                        scan_in[row+1][col] = scan_out [row] [col];
                    else    // odd row, move left
                        scan_in[row][col-1] = scan_out [row] [col];
 
                end
                    
            end
        end
    end

    //////////////////////////////////////
    //                                  //
    //      Next State                  //
    //                                  //
    //////////////////////////////////////


    always_ff @(posedge clk) begin

        result_packed <= result_packed_n;

    end



endmodule







                 



