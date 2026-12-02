// -----------------------------------------------------------------------------
// Module: alu
// Project: EE 310 HWE 5 - uP3 ALU (purely combinational)
// Notes:
//   - opcode is the full 8-bit IR opcode (undefined opcodes behave like NOP)
//   - Z is a don't-care for STORE and all JUMP instructions; we hold AC (as NOP)
//   - ZFLG / NFLG are based on the AC input, per the assignment
// -----------------------------------------------------------------------------
module alu (
    input  logic signed [7:0] MDR,
    input  logic signed [7:0] AC,
    input  logic signed [7:0] addr_value,
    input  logic        [7:0] opcode,
    output logic signed [7:0] Z,
    output logic              nflg,
    output logic              zflg
);

always_comb
begin
    // Default / don't-care value: hold AC (same as NOP)
    Z = AC;

    case (opcode)
        8'h00: Z = AC;                      // NOP
        8'h01: Z = MDR;                     // LOAD
        8'h02: Z = addr_value;              // LOADI
        8'h03: Z = AC;                      // STORE (Z don't care)
        8'h04: Z = 8'sd0;                   // CLR
        8'h05: Z = AC + MDR;                // ADD
        8'h06: Z = AC + addr_value;         // ADDI
        8'h07: Z = AC - MDR;                // SUBT
        8'h08: Z = AC - addr_value;         // SUBTI
        8'h09: Z = 8'sd0 - MDR;             // NEG
        8'h0A: Z = ~MDR;                    // NOT
        8'h0B: Z = AC & MDR;                // AND
        8'h0C: Z = AC | MDR;                // OR
        8'h0D: Z = AC ^ MDR;                // XOR
        8'h0E: Z = AC <<< addr_value[2:0];  // SHL (lower 3 bits only)
        8'h0F: Z = AC >>> addr_value[2:0];  // SHR (lower 3 bits only)
        8'h10,                              // JUMP
        8'h11,                              // JNEG
        8'h12,                              // JPOSZ
        8'h13,                              // JZERO
        8'h14: Z = AC;                      // JNZER (Z don't care)
        default: Z = AC;                    // undefined opcodes act like NOP
    endcase

    // Flags are based on the AC input, not Z
    zflg = (AC == 8'sd0);
    nflg = (AC <  8'sd0);
end

endmodule
