// 06_02_formula_1_pipe_aware_fsm.sv
module formula_1_pipe_aware_fsm
(
    input               clk,
    input               rst,
    input               arg_vld,
    input        [31:0] a,
    input        [31:0] b,
    input        [31:0] c,
    output logic        res_vld,
    output logic [31:0] res,
    // isqrt interface
    output logic        isqrt_x_vld,
    output logic [31:0] isqrt_x,
    input               isqrt_y_vld,
    input        [15:0] isqrt_y
);

    enum logic [1:0] { IDLE, LOAD_B, LOAD_C, WAIT } state;
    logic [1:0] res_cnt;

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            res_vld <= 0;
            res <= 0;
            isqrt_x_vld <= 0;
            isqrt_x <= 0;
            res_cnt <= 0;
        end else begin
            // Импульсные сигналы по умолчанию 0
            res_vld <= 0;
            isqrt_x_vld <= 0;

            // FSM
            case (state)
                IDLE: if (arg_vld) begin
                    isqrt_x_vld <= 1; isqrt_x <= a;
                    res <= 0; res_cnt <= 0;
                    state <= LOAD_B;
                end
                LOAD_B: begin
                    isqrt_x_vld <= 1; isqrt_x <= b;
                    state <= LOAD_C;
                end
                LOAD_C: begin
                    isqrt_x_vld <= 1; isqrt_x <= c;
                    state <= WAIT;
                end
            endcase

            // Сбор результатов
            if (isqrt_y_vld) begin
                res <= res + 32'(isqrt_y);
                if (res_cnt == 2) begin
                    res_vld <= 1;
                    state <= IDLE;
                end else begin
                    res_cnt <= res_cnt + 1;
                end
            end
        end
    end
endmodule