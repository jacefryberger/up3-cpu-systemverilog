module control
(
    input  logic       CLK,
    input  logic       RESET,
    input  logic       ZFLG,
    input  logic       NFLG,
    input  logic [7:0] opcode,

    output logic       FETCH,
    output logic       LOAD_AC,
    output logic       LOAD_IRU,
    output logic       LOAD_IRL,
    output logic       LOAD_PC,
    output logic       INCR_PC,
    output logic       STORE_MEM,
    output logic [3:0] STATE          // widened from 3 to 4 bits (11 states)
);

    typedef enum logic [3:0] {
        Start  = 4'd0,
        PrepU  = 4'd1,
        FetchU = 4'd2,
        PrepL  = 4'd3,
        FetchL = 4'd4,
        ExecI  = 4'd5,    // Class 2: LOADI, ADDI, SUBTI, SHL, SHR
        ExecMa = 4'd6,    // Class 3 (a): MAR <- IRL, memory read
        ExecMb = 4'd7,    // Class 3 (b): AC <- ALU(MDR)
        ExecS  = 4'd8,    // Class 4: STORE
        ExecJ  = 4'd9,    // Class 5: JUMP and conditional jumps
        Exec1  = 4'd10    // Class 1: NOP, CLR
    } STATE_TYPE;

    STATE_TYPE curr_state;

    // ---------------------------------------------------------------
    // Opcode class decode
    // ---------------------------------------------------------------
    logic is_c1, is_c2, is_c3, is_c4, is_c5;

    always_comb begin
        is_c1 = 1'b0; is_c2 = 1'b0; is_c3 = 1'b0; is_c4 = 1'b0; is_c5 = 1'b0;
        case (opcode)
            8'h00, 8'h04:                                    is_c1 = 1'b1; // NOP, CLR
            8'h02, 8'h06, 8'h08, 8'h0E, 8'h0F:               is_c2 = 1'b1; // value arg
            8'h01, 8'h05, 8'h07, 8'h09, 8'h0A,
            8'h0B, 8'h0C, 8'h0D:                             is_c3 = 1'b1; // memory read
            8'h03:                                           is_c4 = 1'b1; // STORE
            8'h10, 8'h11, 8'h12, 8'h13, 8'h14:               is_c5 = 1'b1; // jumps
            default: ;
        endcase
    end

    // Jump condition (only used in ExecJ)
    logic jump_taken;

    always_comb begin
        case (opcode)
            8'h10:   jump_taken = 1'b1;     // JUMP
            8'h11:   jump_taken = NFLG;     // JNEG:  AC <  0
            8'h12:   jump_taken = ~NFLG;    // JPOSZ: AC >= 0
            8'h13:   jump_taken = ZFLG;     // JZERO: AC == 0
            8'h14:   jump_taken = ~ZFLG;    // JNZER: AC != 0
            default: jump_taken = 1'b0;
        endcase
    end

    // ---------------------------------------------------------------
    // State register: changes on the FALLING edge of CLK
    // ---------------------------------------------------------------
    always_ff @(negedge CLK or posedge RESET) begin
        if (RESET)
            curr_state <= Start;
        else begin
            case (curr_state)
                Start:   curr_state <= PrepU;
                PrepU:   curr_state <= FetchU;

                // IRU has been loaded, so opcode is valid here.
                // 1-byte instructions skip the lower-byte fetch.
                FetchU:  curr_state <= is_c1 ? Exec1 : PrepL;

                PrepL:   curr_state <= FetchL;

                // IRL has been loaded: choose the execution state
                FetchL: begin
                    if      (is_c2) curr_state <= ExecI;
                    else if (is_c3) curr_state <= ExecMa;
                    else if (is_c4) curr_state <= ExecS;
                    else if (is_c5) curr_state <= ExecJ;
                    else            curr_state <= PrepU;   // undefined opcode
                end

                ExecI:   curr_state <= PrepU;
                ExecMa:  curr_state <= ExecMb;
                ExecMb:  curr_state <= PrepU;
                ExecS:   curr_state <= PrepU;
                ExecJ:   curr_state <= PrepU;
                Exec1:   curr_state <= PrepU;

                default: curr_state <= Start;
            endcase
        end
    end

    assign STATE = curr_state;

    // ---------------------------------------------------------------
    // Outputs depend only on the state (and opcode/flags where noted)
    // ---------------------------------------------------------------
    always_comb begin
        FETCH     = 1'b0;
        LOAD_AC   = 1'b0;
        LOAD_IRU  = 1'b0;
        LOAD_IRL  = 1'b0;
        LOAD_PC   = 1'b0;
        INCR_PC   = 1'b0;
        STORE_MEM = 1'b0;

        case (curr_state)
            Start:  ;                                                   // all 0
            PrepU:  FETCH = 1'b1;                                       // MAR <- PC
            FetchU: begin FETCH = 1'b1; LOAD_IRU = 1'b1; INCR_PC = 1'b1; end
            PrepL:  FETCH = 1'b1;                                       // MAR <- PC
            FetchL: begin FETCH = 1'b1; LOAD_IRL = 1'b1; INCR_PC = 1'b1; end

            ExecI:  LOAD_AC = 1'b1;                                     // AC <- Z (uses value)
            ExecMa: ;                                                   // FETCH=0: MAR <- IRL
            ExecMb: LOAD_AC = 1'b1;                                     // AC <- Z (uses MDR)
            ExecS:  STORE_MEM = 1'b1;                                   // mem[IRL] <- AC
            ExecJ:  LOAD_PC = jump_taken;                               // PC <- IRL if taken
            Exec1:  LOAD_AC = (opcode == 8'h04);                        // CLR: AC <- 0; NOP: nothing

            default: ;
        endcase
    end

endmodule
