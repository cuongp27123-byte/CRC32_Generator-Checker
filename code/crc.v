module crc32 (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        data_valid,   
    input  wire        data_in,
    input  wire        mode,     
    output wire [31:0] crc_out,
    output reg         pass
);

    parameter POLY = 32'h04C11DB7;
    parameter INIT = 32'hFFFFFFFF;

    reg [31:0] crc;

    wire fb;
    wire [31:0] crc_shift;
    wire [31:0] crc_next;

    assign fb        = crc[31] ^ data_in;
    assign crc_shift = crc << 1;
    assign crc_next  = (fb) ? (crc_shift ^ POLY) : crc_shift;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            crc <= INIT;
            pass <= 1'b0;
        end else if (data_valid) begin
            crc <= crc_next;
            pass <= 1'b0;
        end else if (mode) begin
            if (crc == 32'h00000000)
              pass <= 1'b1;
        end
    end

    assign crc_out = crc;
endmodule