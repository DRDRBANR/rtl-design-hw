//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_2_pipe_using_circular
(
    input         clk,
    input         rst,

    input         arg_vld,
    input  [31:0] a,
    input  [31:0] b,
    input  [31:0] c,

    output        res_vld,
    output [31:0] res
);

    // Task:
    //
    // Implement a pipelined module formula_2_pipe_using_circular
    // that computes the result of the formula defined in the file formula_2_fn.svh.
    //
    // The requirements:
    //
    // 1. The module formula_2_pipe has to be pipelined.
    //
    // It should be able to accept a new set of arguments a, b and c
    // arriving at every clock cycle.
    //
    // It also should be able to produce a new result every clock cycle
    // with a fixed latency after accepting the arguments.
    //
    // 2. Your solution should instantiate exactly 3 instances
    // of a pipelined isqrt module, which computes the integer square root.
    //
    // 3. Your solution should use circular buffers instead of shift registers
    // which were used in 06_04_formula_2_pipe.sv.
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.ru/fsm#state_0
// Предполагаемая задержка модуля isqrt (для 32-битного аргумента обычно 16 тактов)
    localparam N_STAGES = 16;

    // -----------------------------------------------------------------------
    // isqrt(c) и задержка аргумента b
    // -----------------------------------------------------------------------
    
    wire        y1_vld;
    wire [15:0] y1;

    isqrt isqrt_1 (
        .clk   (clk),
        .rst   (rst),
        .x_vld (arg_vld),
        .x     (c),
        .y_vld (y1_vld),
        .y     (y1)
    );

    wire        b_del_vld;
    wire [31:0] b_del;

    circular_buffer_with_valid #(
        .width(32),
        .depth(N_STAGES)
    ) cb_b (
        .clk       (clk),
        .rst       (rst),
        .in_valid  (arg_vld),
        .in_data   (b),
        .out_valid (b_del_vld),
        .out_data  (b_del)
    );

    // Регистр суммы 1 (b + isqrt(c))
    logic        sum1_vld;
    logic [31:0] sum1;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sum1_vld <= 1'b0;
            sum1     <= '0;
        end else begin
            sum1_vld <= y1_vld; // y1_vld и b_del_vld приходят синхронно
            if (y1_vld)
                sum1 <= b_del + 32'(y1); // Расширяем 16 бит до 32 бит
        end
    end

    // -----------------------------------------------------------------------
    // isqrt(b + isqrt(c)) и задержка аргумента a
    // -----------------------------------------------------------------------

    wire        y2_vld;
    wire [15:0] y2;

    isqrt isqrt_2 (
        .clk   (clk),
        .rst   (rst),
        .x_vld (sum1_vld),
        .x     (sum1),
        .y_vld (y2_vld),
        .y     (y2)
    );

    wire        a_del_vld;
    wire [31:0] a_del;

    circular_buffer_with_valid #(
        .width(32),
        .depth(2 * N_STAGES + 1)
    ) cb_a (
        .clk       (clk),
        .rst       (rst),
        .in_valid  (arg_vld),
        .in_data   (a),
        .out_valid (a_del_vld),
        .out_data  (a_del)
    );

    // Регистр суммы 2 (a + isqrt(...))
    logic        sum2_vld;
    logic [31:0] sum2;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sum2_vld <= 1'b0;
            sum2     <= '0;
        end else begin
            sum2_vld <= y2_vld; 
            if (y2_vld)
                sum2 <= a_del + 32'(y2);
        end
    end

    // -----------------------------------------------------------------------
    // Финальный isqrt
    // -----------------------------------------------------------------------

    wire        y3_vld;
    wire [15:0] y3;

    isqrt isqrt_3 (
        .clk   (clk),
        .rst   (rst),
        .x_vld (sum2_vld),
        .x     (sum2),
        .y_vld (y3_vld),
        .y     (y3)
    );

    // Назначаем выходы модуля
    assign res_vld = y3_vld;
    assign res     = 32'(y3);

endmodule
