module up3_cu
(
    input  logic       CLK,
    input  logic       RESET,

    output logic       FETCH,
    output logic       LOAD_AC,
    output logic       LOAD_IRU,
    output logic       LOAD_IRL,
    output logic       LOAD_PC,
    output logic       INCR_PC,
    output logic       STORE_MEM,

    output logic [3:0] STATE,       // widened to 4 bits
    output logic [7:0] PC,
    output logic [7:0] opcode,
    output logic [7:0] value,
    output logic [7:0] AC_out,      // new: accumulator
    output logic [7:0] MAR,         // new: address bus (RAM address)
    output logic [7:0] MDR_out      // new: RAM output
);

    // Internal data buses
    logic [7:0] address;
    logic [7:0] MDR;
    logic [7:0] AC_bus;
    logic [7:0] Z;
    logic [7:0] PC_bus;
    logic [7:0] opcode_bus;
    logic [7:0] value_bus;

    // ALU status flags
    logic nflg;
    logic zflg;

    // Control unit
    control CU
    (
        .CLK(CLK),
        .RESET(RESET),
        .ZFLG(zflg),
        .NFLG(nflg),
        .opcode(opcode_bus),
        .FETCH(FETCH),
        .LOAD_AC(LOAD_AC),
        .LOAD_IRU(LOAD_IRU),
        .LOAD_IRL(LOAD_IRL),
        .LOAD_PC(LOAD_PC),
        .INCR_PC(INCR_PC),
        .STORE_MEM(STORE_MEM),
        .STATE(STATE)
    );

    // Address multiplexer
    mux2by1 address_mux
    (
        .sel(FETCH),
        .in0(value_bus),
        .in1(PC_bus),
        .out(address)
    );

    // RAM
    ramlpm RAM
    (
        .address(address),
        .clock(CLK),
        .data(AC_bus),
        .wren(STORE_MEM),
        .q(MDR)
    );

    // Program Counter
    pc PC_register
    (
        .addr_value(value_bus),
        .clk(CLK),
        .LOAD_PC(LOAD_PC),
        .INCR_PC(INCR_PC),
        .RESET(RESET),
        .PC(PC_bus)
    );

    // Instruction Register
    ir IR_register
    (
        .MDR(MDR),
        .clk(CLK),
        .LOAD_IRU(LOAD_IRU),
        .LOAD_IRL(LOAD_IRL),
        .RESET(RESET),
        .opcode(opcode_bus),
        .addr_value(value_bus)
    );

    // Accumulator
    ac AC_register
    (
        .Z(Z),
        .clk(CLK),
        .LOAD_AC(LOAD_AC),
        .AC(AC_bus)
    );

    // ALU
    alu ALU_unit
    (
        .MDR(MDR),
        .AC(AC_bus),
        .addr_value(value_bus),
        .opcode(opcode_bus),
        .Z(Z),
        .nflg(nflg),
        .zflg(zflg)
    );

    assign PC     = PC_bus;
    assign opcode = opcode_bus;
    assign value  = value_bus;
    assign AC_out = AC_bus;
    assign MAR    = address;
    assign MDR_out = MDR;

endmodule
