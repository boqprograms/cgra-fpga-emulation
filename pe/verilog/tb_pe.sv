`timescale 1ns/1ps
`include "sys_defs.svh"


module tb_pe ();


    integer write_file, read_file;


    reg clk, clear, is_scan, writeback, start;

    DATA_CHAIN_PACKET packet_in;
    reg [`SIZE-1:0] a_in, b_in;
    reg [`SIZE-1:0] north_in, east_in, south_in, west_in;

    wire [`SIZE-1:0] a_out, b_out, result;
    DATA_CHAIN_PACKET packet_out;
    

    initial begin
        $fsdbDumpfile("tb_pe.fsdb");
        $fsdbDumpvars(0, DUT, "+all", "+struct");

        read_file = $fopen("pe_goldenbrick.txt", "r");
        if (read_file == 0) begin
            $fatal("Can't open pe_goldenbrick.txt");
        end

        write_file = $fopen("pe_testbench.txt", "w");
        if (write_file == 0) begin
            $fatal("Can't open pe_testbench.txt");
        end

    end


    string line;
    int is_data_line;


    initial begin
        
        clk         =   1'b0;


        while (!$feof(read_file)) begin
            @(negedge clk);
            #1;

            is_scan = 1'b0;

            line = "";
            void'($fgets(line, read_file));

            if (line == "clear=x     writeback=x     is_scan=x     start=x     |     a_in=xxxxxxxxxxxxxxxx     b_in=xxxxxxxxxxxxxxxx     north_in=xxxxxxxxxxxxxxxx     east_in=xxxxxxxxxxxxxxxx     south_in=xxxxxxxxxxxxxxxx     west_in=xxxxxxxxxxxxxxxx     |     PACKET_IN:     input_packet_type=x     overwritten_packet_type=x     reserved=xxxxx     op=xxx     a_dir=xx     b_dir=xx     use_original_values=x     use_immediate=x     immediate=xxxxxxxxxxxxxxxx     prev_accum=xxxxxxxxxxxxxxxx     prev_result=xxxxxxxxxxxxxxxx     selected_a=xxxxxxxxxxxxxxxx     selected_b=xxxxxxxxxxxxxxxx     |     result=0000000000000000     input_packet_type=x     overwritten_packet_type=x     reserved=xxxxx     op=xxx     a_dir=xx     b_dir=xx     use_original_values=x     use_immediate=x     immediate=xxxxxxxxxxxxxxxx     prev_accum=xxxxxxxxxxxxxxxx     prev_result=xxxxxxxxxxxxxxxx     selected_a=xxxxxxxxxxxxxxxx     selected_b=xxxxxxxxxxxxxxxx\n") begin
                line = "";
                void'($fgets(line, read_file));
            end


            if (line == "\n") begin
                line = "";
                void'($fgets(line, read_file));
            end


            if (line == "CONFIG PACKET:\n") begin
                line = "";
                void'($fgets(line, read_file));
            end


            is_data_line = $sscanf(line,
                "clear=%b     writeback=%b     is_scan=%b     start=%b     |     a_in=%b     b_in=%b     north_in=%b     east_in=%b     south_in=%b     west_in=%b     |     PACKET_IN:     input_packet_type=%b     overwritten_packet_type=%b     reserved=%b     op=%b     a_dir=%b     b_dir=%b     use_original_values=%b     use_immediate=%b     immediate=%b     prev_accum=%b     prev_result=%b     selected_a=%b     selected_b=%b     |     result=%*b     input_packet_type=%*b     overwritten_packet_type=%*b     reserved=%*b     op=%*b     a_dir=%*b     b_dir=%*b     use_original_values=%*b     use_immediate=%*b     immediate=%*b     prev_accum=%*b     prev_result=%*b     selected_a=%*b     selected_b=%*b",
                clear,
                writeback,
                is_scan,
                start,
                a_in,
                b_in,
                north_in,
                east_in,
                south_in,
                west_in,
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

            if (is_data_line != 23) begin
                // $fdisplay(write_file, "");
            end

        end

        $fclose(read_file);
        $fclose(write_file);
        $finish;

    end

    

    always @(posedge clk) begin

        if (is_scan) begin
            $fdisplay(write_file, "\nCONFIG PACKET:");
        end

        $fdisplay(write_file,
            "clear=%b     writeback=%b     is_scan=%b     start=%b     |     a_in=%b     b_in=%b     north_in=%b     east_in=%b     south_in=%b     west_in=%b     |     PACKET_IN:     input_packet_type=%b     overwritten_packet_type=%b     reserved=%b     op=%b     a_dir=%b     b_dir=%b     use_original_values=%b     use_immediate=%b     immediate=%b     prev_accum=%b     prev_result=%b     selected_a=%b     selected_b=%b     |     result=%b     input_packet_type=%b     overwritten_packet_type=%b     reserved=%b     op=%b     a_dir=%b     b_dir=%b     use_original_values=%b     use_immediate=%b     immediate=%b     prev_accum=%b     prev_result=%b     selected_a=%b     selected_b=%b",
            clear,
            writeback,
            is_scan,
            start,
            a_in,
            b_in,
            north_in,
            east_in,
            south_in,
            west_in,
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
            packet_in.PE_PACKET.selected_b,
            result,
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
            packet_out.PE_PACKET.selected_b
        );



    end




    always #10 clk = ~clk;


    pe DUT(
        .clk(clk),
        .clear(clear),
        .writeback(writeback),
        .is_scan(is_scan),
        .start(start),

        .packet_in(packet_in),

        .a_in(a_in),
        .b_in(b_in),
        
        .north_in(north_in),       
        .east_in(east_in),
        .south_in(south_in),
        .west_in(west_in),

        //Outputs
        .result(result),
        .packet_out(packet_out)
    );


endmodule





