module ir(
    input logic [7:0] MDR,
    input logic clk,
    input logic LOAD_IRU,
    input logic LOAD_IRL,
    input logic RESET,
    output logic [7:0] opcode,
    output logic [7:0] addr_value
);

always_ff @(posedge clk or posedge RESET)
begin
    if (RESET)
    begin
        opcode <= 8'b0;
        addr_value <= 8'b0;
    end
    else
    begin
        if (LOAD_IRU && !LOAD_IRL)
        begin
            opcode <= MDR;
        end

        if (LOAD_IRL && !LOAD_IRU)
        begin
            addr_value <= MDR;
        end
    end
end

endmodule