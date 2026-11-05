`include "sys_defs.svh"

module tb_controller();

    int read_file, write_file;


    initial begin

        $fsdbDumpfile("tb_controller.fsdb");
        $fsdbDumpvars(0, DUT, "+all");

        read_file = $fopen("controllerGoldenbrick.in", "r");
        if (read_file == 0) begin
            $fatal("Cannot open controllerGoldenbrick.in");
        end

        write_file = $fopen("controller_testbench.txt", "w");
        if (write_file == 0) begin
            $fatal("Cannot open controller_testbench.txt");
        end

    end




    int is_scan_line;
    string line = "";

    logic clk, resetn, is_scan, start;
    DATA_CHAIN_PACKET packet_in;


    logic clear;
    logic writeback [`N-1:0]; // goes to each ROW of the peArray (turn on as necessary)
    DATA_CHAIN_PACKET packet_out; // idk where this goes
    logic read_request, write_request;
    MEMORY_ADDRESS read_address; // Memory A & B
    MEMORY_ADDRESS write_address; // Result Memory




    initial begin

        
        clk = 1'b0;
        resetn = 1'b0;
        is_scan = 1'b0;
        start = 1'b0;

        @(posedge clk);
        @(posedge clk);
        @(posedge clk);
        #1;
        resetn = 1'b1;
        @(posedge clk);
        @(posedge clk);
        @(posedge clk);

        is_scan = 1'b1;
    
        while (!$feof(read_file)) begin

            @(negedge clk);
            is_scan_line = 0;

            void'($fgets(line, read_file));
            is_scan_line = $sscanf(line,
                                "func_type=%b state=%b target=%b seq_target=%b count=%b writeback_rows=%b memory_read=%b memory_write=%b read_address=%b write_address=%b",
                                packet_in.CONTROLLER_PACKET.func_type, packet_in.CONTROLLER_PACKET.state, packet_in.CONTROLLER_PACKET.target, packet_in.CONTROLLER_PACKET.seq_write_only_target, packet_in.CONTROLLER_PACKET.count, packet_in.CONTROLLER_PACKET.writeback_rows, packet_in.CONTROLLER_PACKET.memory_read, packet_in.CONTROLLER_PACKET.memory_write, packet_in.CONTROLLER_PACKET.read_address, packet_in.CONTROLLER_PACKET.write_address);

            if (line == "") begin
                continue;
            end else if (is_scan_line == 10) begin
                //$fdisplay(write_file, "poo");  
            end else begin
                $display(write_file, "Unrecognized line in controllerGoldenbrick.in");
                $fatal("Unrecognized line in controllerGoldenbrick.in");
            end

            @(posedge clk);
            is_scan = 1'b0;
            @(posedge clk);
            @(posedge clk);
            @(posedge clk);
            @(posedge clk);
            is_scan = 1'b1;

        end

        is_scan = 1'b0;
        
        @(posedge clk);
        @(posedge clk);
        @(posedge clk);

        start = 1;


        for(int cycles = 0; cycles < 1500; cycles++) begin
            @(posedge clk);
        end


        $fclose(read_file);
        $fclose(write_file);

        $finish;

    end


    always @(posedge clk) begin

        if (resetn) begin
            $fdisplay(write_file, "clear=%b     writeback=%b%b%b%b%b%b     read_request=%b     write_request=%b     read_address=%b     write_address=%b     |PACKET_OUT:     func_type=%b     state=%b     target=%b     count=%b     writeback_rows=%b%b%b%b%b%b     memory_read=%b     memory_write=%b     read_address=%b     write_address=%b", clear, writeback[5], writeback[4], writeback[3], writeback[2], writeback[1], writeback[0], read_request, write_request, read_address, write_address, packet_out.CONTROLLER_PACKET.func_type, packet_out.CONTROLLER_PACKET.state, packet_out.CONTROLLER_PACKET.target, packet_out.CONTROLLER_PACKET.count, packet_out.CONTROLLER_PACKET.writeback_rows[5], packet_out.CONTROLLER_PACKET.writeback_rows[4], packet_out.CONTROLLER_PACKET.writeback_rows[3], packet_out.CONTROLLER_PACKET.writeback_rows[2], packet_out.CONTROLLER_PACKET.writeback_rows[1], packet_out.CONTROLLER_PACKET.writeback_rows[0], packet_out.CONTROLLER_PACKET.memory_read, packet_out.CONTROLLER_PACKET.memory_write, packet_out.CONTROLLER_PACKET.read_address, packet_out.CONTROLLER_PACKET.write_address);
        end else begin
            $fdisplay(write_file, "Resetting");
        end

    end


    always #5 clk = ~clk;


    assign read_address     =   packet_out.CONTROLLER_PACKET.read_address;
    assign write_address    =   packet_out.CONTROLLER_PACKET.write_address;


    controller DUT (
        .clk(clk),
        .resetn(resetn),
        .is_scan(is_scan),
        .start(start),
        .packet_in(packet_in), // comes from peArray output

        .clear(clear),
        .writeback(writeback), // goes to each ROW of the peArray (turn on as necessary)
        .packet_out(packet_out), // idk where this goes
        .read_request(read_request),
        .write_request(write_request)
    );

endmodule;



