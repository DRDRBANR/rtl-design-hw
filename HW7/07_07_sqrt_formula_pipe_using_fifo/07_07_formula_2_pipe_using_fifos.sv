//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_2_pipe_using_fifos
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
    // Implement a pipelined module formula_2_pipe_using_fifos that computes the result
    // of the formula defined in the file formula_2_fn.svh.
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
    // 3. Your solution should use FIFOs instead of shift registers
    // which were used in 06_04_formula_2_pipe.sv.
    //
    // You can read the discussion of this problem
    // in the article by Yuri Panchul published in
    // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
    // You can download this issue from https://fpga-systems.ru/fsm

// задержка ISQRT
    localparam N = 16;

    // ==========================================
    // isqrt(c) и FIFO для b
    // ==========================================
    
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

    wire [31:0] b_fifo_out;
    
    // Очередь для 'b'. Записываем вместе с аргументами, читаем когда готов корень из 'c'
    flip_flop_fifo_with_counter #(
        .width (32),
        .depth (N)
    ) fifo_b (
        .clk        (clk),
        .rst        (rst),
        .push       (arg_vld),
        .pop        (y1_vld), // Читаем, когда пришел валидный корень
        .write_data (b),
        .read_data  (b_fifo_out),
        .empty      (), // В простом пайплайне не обрабатываем
        .full       ()  
    );

    logic        sum1_vld;
    logic [31:0] sum1;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sum1_vld <= 1'b0;
            sum1     <= '0;
        end else begin
            sum1_vld <= y1_vld;
            if (y1_vld) begin
                sum1 <= b_fifo_out + 32'(y1);
            end
        end
    end

    // ==========================================
    // isqrt(b + isqrt(c)) и FIFO для a
    // ==========================================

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

    wire [31:0] a_fifo_out;

    // Очередь для 'a'. Ждет прохождения первого корня (N), регистра (1) и второго корня (N)
    flip_flop_fifo_with_counter #(
        .width (32),
        .depth (2 * N + 1) 
    ) fifo_a (
        .clk        (clk),
        .rst        (rst),
        .push       (arg_vld),
        .pop        (y2_vld), // Извлекаем когда готов второй корень
        .write_data (a),
        .read_data  (a_fifo_out),
        .empty      (),
        .full       ()
    );

    logic        sum2_vld;
    logic [31:0] sum2;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sum2_vld <= 1'b0;
            sum2     <= '0;
        end else begin
            sum2_vld <= y2_vld;
            if (y2_vld) begin
                sum2 <= a_fifo_out + 32'(y2);
            end
        end
    end

    // ==========================================
    // Финальный isqrt
    // ==========================================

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

    assign res_vld = y3_vld;
    assign res     = 32'(y3);

endmodule

