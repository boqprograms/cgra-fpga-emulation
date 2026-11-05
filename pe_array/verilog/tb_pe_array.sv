module tb_pe_array();


    integer read_file, write_file;

    initial begin


        $fsdbDumpfile("tb_pe_array.fsdb");

        $fsdbDumpvars(0, DUT, "+all");


        read_file = $fopen("./goldenbrick/J4xJ4.in", "r");
        if (read_file == 0) begin
            $fatal("Could not open read file");
        end

        write_file = $fopen("pe_array_testbench.txt", "w");
        if (read_file == 0) begin
            $fatal("Could not open pe_array_testbench.txt");
        end
    end


    logic clk;
    logic start;
    logic clear;
    logic writeback [`N-1:0];

    logic is_scan;
    DATA_CHAIN_PACKET packet_in;
    DATA A [`N-1:0];
    DATA B [`N-1:0];
    DATA result [`N-1:0]; 

    logic [(`N*`SIZE)-1:0] A_packed_tb;
    logic [(`N*`SIZE)-1:0] B_packed_tb;
    logic [(`N*`SIZE)-1:0] result_packed;


    DATA_CHAIN_PACKET packet_out;


    string line;
    int scan_in_line;
    int data_in_line;
    

    initial begin
        clk = 1'b0;
        start = 1'b0;
        is_scan = 1'b0;
        clear = 1'b1;
        writeback = '{`N{1'b0}};

        packet_in.PE_PACKET.input_packet_type           =   `pe_packet_type;
        packet_in.PE_PACKET.overwritten_packet_type     =   `controller_packet_type; //This is intentionally wrong and should be overwritten by the PEs
        packet_in.PE_PACKET.reserved                    =   '0;


        @(posedge clk);
        @(posedge clk);
        @(posedge clk);
        @(posedge clk);
        #1;
        clear = 1'b0;
        is_scan = 1'b1;


        while(!$feof(read_file)) begin

            @(negedge clk);

            line = "";
            void'($fgets(line, read_file));

            scan_in_line = $sscanf(line,
                            "input_packet_type=%b     overwritten_packet_type=%b     reserved=%b     op=%b     a_dir=%b     b_dir=%b     use_original_values=%b     use_immediate=%b     immediate=%b     prev_accum=%b     prev_result=%b     selected_a=%b     selected_b=%b",
                            packet_in.PE_PACKET.input_packet_type,
                            packet_in.PE_PACKET.overwritten_packet_type,
                            packet_in.PE_PACKET.reserved,
                            packet_in.PE_PACKET.op,
                            packet_in.PE_PACKET.a_dir,
                            packet_in.PE_PACKET.b_dir,
                            packet_in.PE_PACKET.use_original_values,
                            packet_in.PE_PACKET.use_immediate,
                            packet_in.PE_PACKET.immediate,
                            packet_in.PE_PACKET.prev_accum,
                            packet_in.PE_PACKET.prev_result,
                            packet_in.PE_PACKET.selected_a,
                            packet_in.PE_PACKET.selected_b);


            data_in_line = $sscanf(line,
                                    "A0=%b A1=%b A2=%b A3=%b B0=%b B1=%b B2=%b B3=%b",
                                    A[0], A[1], A[2], A[3], B[0], B[1], B[2], B[3]);

            //$fdisplay(write_file, data_in_line);
            //$fdisplay(write_file, "matched=%d", scan_in_line);
            if (scan_in_line == 13) begin
            end else if (data_in_line == 8) begin
                #1;
                is_scan = 1'b0;
                start = 1'b1;

            end else begin
                $fdisplay(write_file, "This input line isn't recognized");
            end
        end

        @(negedge clk);


        A = '{`N{'0}};
        B = '{`N{'0}};


        for(int i = 0; i < `N+1; i++) begin
            @(posedge clk);
        end

        

        writeback = '{`N{1'b1}};
        $fdisplay(write_file, "\nWriting back\n"); // THIS IS ONE EXTRA WAIT CYCLE

        for(int i = 0; i < `N; i++) begin
            @(posedge clk);
        end

        

        $fclose(write_file);
        $fclose(read_file);
        $finish;
    end


    generate
        for (genvar i = 0; i < `N; i++) begin
            assign A_packed_tb[`SIZE*i +: `SIZE]            =   A[`N-1-i];
            assign B_packed_tb[`SIZE*i +: `SIZE]            =   B[`N-1-i];   
            assign result[i]                                =   result_packed[`SIZE*i +: `SIZE];          
        end
    endgenerate





    always @(posedge clk) begin
        if (~clear) begin
            if (is_scan) begin
                $fdisplay(write_file,
                        "input_packet_type=%b     overwritten_packet_type=%b     reserved=%b     op=%b     a_dir=%b     b_dir=%b     use_original_values=%b     use_immediate=%b     immediate=%b     prev_accum=%b     prev_result=%b     selected_a=%b     selected_b=%b",
                        packet_out.PE_PACKET.input_packet_type,
                        packet_out.PE_PACKET.overwritten_packet_type,
                        packet_out.PE_PACKET.reserved,
                        packet_out.PE_PACKET.op,
                        packet_out.PE_PACKET.a_dir,
                        packet_out.PE_PACKET.b_dir,
                        packet_out.PE_PACKET.use_original_values,
                        packet_out.PE_PACKET.use_immediate,
                        packet_out.PE_PACKET.immediate,
                        packet_out.PE_PACKET.prev_accum,
                        packet_out.PE_PACKET.prev_result,
                        packet_out.PE_PACKET.selected_a,
                        packet_out.PE_PACKET.selected_b);

            end else begin
                $fdisplay(write_file, "result[3]=%b     result[2]=%b     result[1]=%b     result[0]=%b", result[3], result[2], result[1], result[0]);
            end
        end
    end




    always #5 clk = ~clk;

    pe_array DUT(

        // Default inputs
        .clk(clk),
        .clear(clear),
        .start(start),
        
        // Inputs from controller
        .writeback(writeback),
        .is_scan(is_scan),
        .packet_in(packet_in),

        // Inputs from SRAM
        .A_packed(A_packed_tb),
        .B_packed(B_packed_tb),

        // Outputs
        .packet_out(packet_out),
        .result_packed(result_packed)
    );




endmodule;



