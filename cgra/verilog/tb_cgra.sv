module tb_cgra();

    int read_file, write_file;


    initial begin
        $fdsbDumpfile("tb_cgra.fdsb");
        $fdsbDumpvars(0, DUT, "+all", "+struct");

        read_file = $fopen("cgraGoldenbrick.in", "r");
        if (read_file == 0) begin
            $fatal("Couldn't open cgraGoldenbrick.in");
        end

        write_file = $fopen("tb_cgra.txt", "w");
        if (write_file == 0) begin
            $fatal("Couldn't open tb_cgra.txt");
        end
    end


    logic clk;
    logic resetn;
    logic is_scan;
    DATA_CHAIN_PACKET packet_in;
    DATA_CHAIN_PACKET packet_out;



    always #5 clk = ~clk;

    always begin
        if (resetn) begin

        end
    end


endmodule



