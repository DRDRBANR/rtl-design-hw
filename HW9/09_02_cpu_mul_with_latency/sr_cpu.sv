`include "sr_cpu.svh"

module sr_cpu
(
    input           clk,      // clock
    input           rst,      // reset

    output  [31:0]  imAddr,   // instruction memory address
    input   [31:0]  imData,   // instruction memory data

    input   [ 4:0]  regAddr,  // debug access reg address
    output  [31:0]  regData   // debug access reg data
);
    // control wires
    wire        aluZero;
    wire        pcSrc;
    wire        regWrite;
    wire        aluSrc;
    wire        wdSrc;
    wire  [2:0] aluControl;
    wire        mduStart;
    wire        uses_rs1;
    wire        uses_rs2;

    // instruction decode wires
    wire [ 6:0] cmdOp;
    wire [ 4:0] rd;
    wire [ 2:0] cmdF3;
    wire [ 4:0] rs1;
    wire [ 4:0] rs2;
    wire [ 6:0] cmdF7;
    wire [31:0] immI;
    wire [31:0] immB;
    wire [31:0] immU;

    // --------------------------------------------------------
    // MDU Pipeline Tracker (Отслеживание умножения)
    // --------------------------------------------------------
    logic       mdu_st1_vld;
    logic [4:0] mdu_st1_rd;
    logic       mdu_st2_vld;
    logic [4:0] mdu_st2_rd;

    wire stall; 
    wire mdu_issue = mduStart & ~stall; // Запуск MDU только если конвейер не стоит

    always_ff @(posedge clk) begin
        if (rst) begin
            mdu_st1_vld <= 1'b0;
            mdu_st2_vld <= 1'b0;
        end else begin
            mdu_st1_vld <= mdu_issue;
            mdu_st1_rd  <= rd;

            mdu_st2_vld <= mdu_st1_vld;
            mdu_st2_rd  <= mdu_st1_rd;
        end
    end

    // --------------------------------------------------------
    // Hazard Unit & Forwarding (Разрешение конфликтов)
    // --------------------------------------------------------
    // Условия для STALL (если данные нужны сейчас, а будут готовы только на следующем такте)
    wire rs1_hazard = uses_rs1 && (rs1 != 0) && mdu_st1_vld && (rs1 == mdu_st1_rd);
    wire rs2_hazard = uses_rs2 && (rs2 != 0) && mdu_st1_vld && (rs2 == mdu_st1_rd);
    assign stall = rs1_hazard | rs2_hazard;

    // Условия для BYPASS (если данные из MDU готовы прямо сейчас)
    wire rs1_fwd = uses_rs1 && (rs1 != 0) && mdu_st2_vld && (rs1 == mdu_st2_rd);
    wire rs2_fwd = uses_rs2 && (rs2 != 0) && mdu_st2_vld && (rs2 == mdu_st2_rd);

    // program counter
    wire [31:0] pc;
    wire [31:0] pcBranch = pc + immB;
    wire [31:0] pcPlus4  = pc + 32'd4;
    wire [31:0] pcNext   = pcSrc ? pcBranch : pcPlus4;

    register_with_rst_and_en r_pc
    (
        .clk      ( clk       ),
        .rst      ( rst       ),
        .en       ( ~stall    ), // Остановка PC при stall
        .d        ( pcNext    ),
        .q        ( pc        )
    );

    // program memory access
    assign imAddr = pc >> 2;
    wire [31:0] instr = imData;

    // instruction decode
    sr_decode id
    (
        .instr      ( instr       ),
        .cmdOp      ( cmdOp       ),
        .rd         ( rd          ),
        .cmdF3      ( cmdF3       ),
        .rs1        ( rs1         ),
        .rs2        ( rs2         ),
        .cmdF7      ( cmdF7       ),
        .immI       ( immI        ),
        .immB       ( immB        ),
        .immU       ( immU        )
    );

    // register file
    wire [31:0] rd0;
    wire [31:0] rd1;
    wire [31:0] rd2;
    wire [31:0] wd3;
    
    wire [31:0] mduResult;

    // Выбор данных: из регистрового файла ИЛИ пересылка(bypass) из MDU
    wire [31:0] fwd_rd1 = rs1_fwd ? mduResult : rd1;
    wire [31:0] fwd_rd2 = rs2_fwd ? mduResult : rd2;

    wire we3_real = regWrite & ~stall; // АЛУ не пишет результат при stall

    sr_register_file i_rf
    (
        .clk        ( clk         ),
        .a0         ( regAddr     ),
        .a1         ( rs1         ),
        .a2         ( rs2         ),
        .a3         ( rd          ),
        .a4         ( mdu_st2_rd  ), // Порт MDU
        .rd0        ( rd0         ),
        .rd1        ( rd1         ),
        .rd2        ( rd2         ),
        .wd3        ( wd3         ), // Запись от АЛУ
        .we3        ( we3_real    ), 
        .wd4        ( mduResult   ), // Запись от MDU
        .we4        ( mdu_st2_vld )  
    );

    // alu
    wire [31:0] srcB = aluSrc ? immI : fwd_rd2;
    wire [31:0] aluResult;

    sr_alu alu
    (
        .srcA       ( fwd_rd1     ), // Используем данные после bypass
        .srcB       ( srcB        ),
        .oper       ( aluControl  ),
        .zero       ( aluZero     ),
        .result     ( aluResult   )
    );
    
    // mdu (Умножитель)
    sr_mdu mdu
    (
        .clk        ( clk         ),
        .srcA       ( fwd_rd1     ), // MDU тоже использует данные после bypass
        .srcB       ( fwd_rd2     ),
        .result     ( mduResult   )
    );

    assign wd3 = wdSrc ? immU : aluResult;

    // control
    sr_control sm_control
    (
        .cmdOp      ( cmdOp       ),
        .cmdF3      ( cmdF3       ),
        .cmdF7      ( cmdF7       ),
        .aluZero    ( aluZero     ),
        .pcSrc      ( pcSrc       ),
        .regWrite   ( regWrite    ),
        .aluSrc     ( aluSrc      ),
        .wdSrc      ( wdSrc       ),
        .aluControl ( aluControl  ),
        .mduStart   ( mduStart    ),
        .uses_rs1   ( uses_rs1    ),
        .uses_rs2   ( uses_rs2    )
    );

    // debug register access
    assign regData = (regAddr != '0) ? rd0 : pc;

endmodule