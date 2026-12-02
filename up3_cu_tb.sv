module up3_cu_tb
(
    input  logic [3:0] KEY,
    output logic [9:0] LEDR,
    output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);

    logic       CLK, RESET;
    logic [7:0] PC, opcode, value, AC, MAR, MDR;
    logic       FETCH, LOAD_AC, LOAD_IRU, LOAD_IRL, LOAD_PC, INCR_PC, STORE_MEM;
    logic [3:0] STATE;

    // Display mode: 0 = AC / opcode / value + state,  1 = PC / MDR / MAR + control lines
    logic       mode;

    assign CLK   = ~KEY[0];     // push button = clock pulse
    assign RESET = ~KEY[1];     // push button = reset (KEY is active low)

    // Each press of KEY[3] toggles the display mode; RESET returns to mode 0
    always_ff @(negedge KEY[3] or posedge RESET) begin
        if (RESET)
            mode <= 1'b0;
        else
            mode <= ~mode;
    end

    up3_cu dut
    (
        .CLK(CLK),
        .RESET(RESET),
        .FETCH(FETCH),
        .LOAD_AC(LOAD_AC),
        .LOAD_IRU(LOAD_IRU),
        .LOAD_IRL(LOAD_IRL),
        .LOAD_PC(LOAD_PC),
        .INCR_PC(INCR_PC),
        .STORE_MEM(STORE_MEM),
        .STATE(STATE),
        .PC(PC),
        .opcode(opcode),
        .value(value),
        .AC_out(AC),
        .MAR(MAR),
        .MDR_out(MDR)
    );

    // Three 2-digit hex groups, left to right: HEX5-4, HEX3-2, HEX1-0
    logic [7:0] d_left, d_mid, d_right;

    always_comb begin
        if (mode) begin
            d_left  = PC;
            d_mid   = MDR;
            d_right = MAR;
        end
        else begin
            d_left  = AC;
            d_mid   = opcode;
            d_right = value;
        end
    end

    dualseg7 seg_left  (.data(d_left),  .blank(1'b0), .test(1'b0), .HEX1(HEX5), .HEX0(HEX4));
    dualseg7 seg_mid   (.data(d_mid),   .blank(1'b0), .test(1'b0), .HEX1(HEX3), .HEX0(HEX2));
    dualseg7 seg_right (.data(d_right), .blank(1'b0), .test(1'b0), .HEX1(HEX1), .HEX0(HEX0));

    // LEDR[9] shows the mode; the rest show the state (mode 0) or control lines (mode 1)
    always_comb begin
        LEDR = 10'b0;
        LEDR[9] = mode;
        if (mode)
            LEDR[6:0] = {STORE_MEM, LOAD_IRU, LOAD_IRL, LOAD_AC, LOAD_PC, INCR_PC, FETCH};
        else
            LEDR[3:0] = STATE;
    end

endmodule
