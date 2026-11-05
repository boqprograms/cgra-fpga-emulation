module tb_datapath();

    

    
    int config_file, write_file;


    initial begin
        $fsdbDumpfile("tb_datapath.fsdb");
        $fsdbDumpvars(0, DUT, "+all", "+struct");

        config_file = $fopen("datapathGoldenbrick.in", "r");
        if (config_file == 0) begin
            $fatal("Couldn't open datapathGoldenbrick.in");
        end

        write_file = $fopen("tb_datapath.txt", "w");
        if (write_file == 0) begin
            $fatal("Couldn't open tb_datapath.txt");
        end
    end


    string line;
    int pe_config_packet;
    int controller_config_packet;
    logic is_pe_config_line;
    logic is_controller_config_line;

    logic clk;
    logic resetn;
    logic start;
    logic is_scan;
    DATA_CHAIN_PACKET packet_in;
    DATA_CHAIN_PACKET packet_out;


    initial begin
        //initialize_mem();

        clk         =   1'b0;
        resetn      =   1'b0;
        is_scan     =   1'b0;
        start       =   1'b0;
        packet_in   =  '0;

        @(posedge clk); 
        @(posedge clk);
        @(negedge clk);
        #1;
        start       =   1'b1;
        @(posedge clk);
        @(posedge clk);
        @(negedge clk);
        #1;
        resetn      =   1'b1;
        @(posedge clk);
        @(posedge clk);
        
        
        #1;
        is_scan     =   1'b1;

        while (!$feof(config_file)) begin
            @(negedge clk);
            #1;

            line                        =   "";
            pe_config_packet            =   0;
            controller_config_packet    =   0;

            is_controller_config_line   =   1'b0;
            is_pe_config_line           =   1'b0;

            void'($fgets(line, config_file));

            controller_config_packet = $sscanf(line, 
                                    "input_packet_type=%b     overwritten_packet_type=%b     done=%b     reset_asserted=%b     func_type=%b     state=%b     target=%b     seq_write_only_target=%b     count=%b     is_writeback=%b     reserved1=%b     memory_write=%b     write_address=%b     memory_read=%b     read_address=%b     pe_read=%b     reserved2=%b",
                                    packet_in.CONTROLLER_PACKET.input_packet_type, 
                                    packet_in.CONTROLLER_PACKET.overwritten_packet_type,
                                    packet_in.CONTROLLER_PACKET.done,
                                    packet_in.CONTROLLER_PACKET.reset_asserted,
                                    packet_in.CONTROLLER_PACKET.func_type,
                                    packet_in.CONTROLLER_PACKET.state,
                                    packet_in.CONTROLLER_PACKET.target,
                                    packet_in.CONTROLLER_PACKET.seq_write_only_target,
                                    packet_in.CONTROLLER_PACKET.count,
                                    packet_in.CONTROLLER_PACKET.is_writeback,
                                    packet_in.CONTROLLER_PACKET.reserved1,
                                    packet_in.CONTROLLER_PACKET.memory_write,
                                    packet_in.CONTROLLER_PACKET.write_address,
                                    packet_in.CONTROLLER_PACKET.memory_read,
                                    packet_in.CONTROLLER_PACKET.read_address,
                                    packet_in.CONTROLLER_PACKET.pe_read,
                                    packet_in.CONTROLLER_PACKET.reserved2
                                    );

            pe_config_packet = $sscanf(line,
                "input_packet_type=%b overwritten_packet_type=%b reserved=%b op=%b a_dir=%b b_dir=%b use_original_values=%b use_immediate=%b immediate=%b prev_accum=%b prev_result=%b selected_a=%b selected_b=%b",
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
                packet_in.PE_PACKET.selected_b
            );


            if (controller_config_packet == 19) begin
                is_controller_config_line = 1'b1;
            end else if (pe_config_packet == 13)begin
                is_pe_config_line = 1'b1;
            end else if (line == "") begin 
                continue;
            end else begin
                $fdisplay(write_file, "poo-line");
            end

        end

        is_scan = 1'b0;
        //start = 1'b0;

        for(int i = 0; i < 2000; i++) begin
            @(posedge clk);
        end
    
        $fclose(config_file);
        $fclose(write_file);
        $finish;

    end

    always #5000 clk = ~clk;

    always @(posedge clk) begin
        if (resetn) begin
            if (is_scan) begin
                if (is_controller_config_line) begin
                    $fdisplay(write_file, "Controller config line");
                end else begin
                    $fdisplay(write_file, "PE config line");
                end
            end else begin
            $fdisplay(write_file, "Cycle");
            end
        end
    end


    datapath DUT(
        .clk(clk),
        .resetn(resetn),
        .start(start), 
        .is_scan(is_scan),
        .packet_in(packet_in),
        .packet_out(packet_out)
    );



endmodule



