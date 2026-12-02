module dualseg7 (
    input  logic [7:0] data,
    input  logic       blank,
    input  logic       test,
    output logic [6:0] HEX0,
    output logic [6:0] HEX1
);

    // Lower 4 bits go to HEX0
    seg7 digit0 (
        .data     (data[3:0]),
        .blank    (blank),
        .test     (test),
        .segments (HEX0)
    );

    // Upper 4 bits go to HEX1
    seg7 digit1 (
        .data     (data[7:4]),
        .blank    (blank),
        .test     (test),
        .segments (HEX1)
    );

endmodule