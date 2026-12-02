module ac(
    input logic [7:0] Z,
    input logic clk,
    input logic LOAD_AC,
    output logic [7:0] AC
);

always_ff @(posedge clk)
begin
    if (LOAD_AC)
    begin
        AC <= Z;
    end
end

endmodule