
module mux2by1
(
    input  logic       sel,
    input  logic [7:0] in0,
    input  logic [7:0] in1,
    output logic [7:0] out
);

    always_comb
    begin
        if (sel == 1'b0)
            out = in0;
        else
            out = in1;
    end

endmodule
