module pc(
    input logic [7:0] addr_value,
    input logic clk,
    input logic LOAD_PC,
    input logic INCR_PC,
    input logic RESET,
    output logic [7:0] PC
);

always_ff @(posedge clk or posedge RESET)
begin
    if (RESET)
    begin
        PC <= 8'b0;
    end
    else if (LOAD_PC)
    begin
        PC <= addr_value;
    end
    else if (INCR_PC)
    begin
        PC <= PC + 8'b1;
    end
end

endmodule