//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_2_pipe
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

    // ИСПРАВЛЕНИЕ: Меняем глубину конвейера на 16 (стандарт для 32-bit isqrt)
//     localparam N_STAGES = 16; 

//     //------------------------------------------------------------------------
//     // Этап 1: isqrt(c) и задержка b
//     //------------------------------------------------------------------------
    
//     logic        sqrt_c_vld;
//     logic [15:0] sqrt_c_res;

//     logic        b_d1_vld;
//     logic [31:0] b_d1_data;

//     // Считаем корень из C
//     isqrt #(.n_pipe_stages(N_STAGES)) isqrt_c (
//         .clk   (clk),
//         .rst   (rst),
//         .x_vld (arg_vld),
//         .x     (c),
//         .y_vld (sqrt_c_vld),
//         .y     (sqrt_c_res)
//     );

//     // Задерживаем B, чтобы дождаться корня из C
//     shift_register_with_valid #(
//         .width(32),
//         .depth(N_STAGES)
//     ) sr_b (
//         .clk(clk), .rst(rst),
//         .in_vld(arg_vld), .in_data(b),
//         .out_vld(b_d1_vld), .out_data(b_d1_data)
//     );

//     //------------------------------------------------------------------------
//     // Этап 2: Сумматор 1 (B + sqrt(C)) и задержка A
//     //------------------------------------------------------------------------

//     logic        sum1_vld;
//     logic [31:0] sum1_res;

//     always_ff @(posedge clk) begin
//         if (rst) begin
//             sum1_vld <= 1'b0;
//             sum1_res <= '0;
//         end else begin
//             // Data Gating
//             sum1_vld <= sqrt_c_vld;
//             if (sqrt_c_vld) begin
//                 sum1_res <= b_d1_data + 32'(sqrt_c_res);
//             end
//         end
//     end

//     // Задерживаем A. 
//     // Ему нужно ждать: N (первый корень) + 1 (сумматор) + N (второй корень)
//     logic        a_d2_vld;
//     logic [31:0] a_d2_data;

//     shift_register_with_valid #(
//         .width(32),
//         .depth(2 * N_STAGES + 1)
//     ) sr_a (
//         .clk(clk), .rst(rst),
//         .in_vld(arg_vld), .in_data(a),
//         .out_vld(a_d2_vld), .out_data(a_d2_data)
//     );

//     //------------------------------------------------------------------------
//     // Этап 3: isqrt(sum1) и Сумматор 2
//     //------------------------------------------------------------------------

//     logic        sqrt_sum1_vld;
//     logic [15:0] sqrt_sum1_res;

//     // Считаем корень промежуточной суммы
//     isqrt #(.n_pipe_stages(N_STAGES)) isqrt_int1 (
//         .clk   (clk),
//         .rst   (rst),
//         .x_vld (sum1_vld),
//         .x     (sum1_res),
//         .y_vld (sqrt_sum1_vld),
//         .y     (sqrt_sum1_res)
//     );

//     logic        sum2_vld;
//     logic [31:0] sum2_res;

//     always_ff @(posedge clk) begin
//         if (rst) begin
//             sum2_vld <= 1'b0;
//             sum2_res <= '0;
//         end else begin
//             sum2_vld <= sqrt_sum1_vld;
//             if (sqrt_sum1_vld) begin
//                 // Складываем задержанное A с результатом второго корня
//                 sum2_res <= a_d2_data + 32'(sqrt_sum1_res);
//             end
//         end
//     end

//     //------------------------------------------------------------------------
//     // Этап 4: Финальный isqrt и выход
//     //------------------------------------------------------------------------

//     logic        res_vld_w;
//     logic [15:0] res_w;

//     isqrt #(.n_pipe_stages(N_STAGES)) isqrt_final (
//         .clk   (clk),
//         .rst   (rst),
//         .x_vld (sum2_vld),
//         .x     (sum2_res),
//         .y_vld (res_vld_w),
//         .y     (res_w)
//     );

//     // Приведение типов
//     assign res_vld = res_vld_w;
//     assign res     = 32'(res_w);

// endmodule

    localparam N = 16;  
    
    //для первого модуля
    wire [15:0] sqrt_c;
    wire        sqrt_c_vld;


    wire [15:0] sqrt_b_plus_sqrt_c;
    wire        sqrt_b_plus_sqrt_c_vld;
    
    //первый сквирт-модуль
    isqrt isqrt_1 (
        .clk     (clk),
        .rst     (rst),
        .x_vld   (arg_vld),
        .x       (c),
        .y_vld   (sqrt_c_vld),
        .y       (sqrt_c)
    );
    
    //задержим b на N тактов, чтобы как на рисунке
    wire [31:0] b_delayed;
    wire        b_delayed_vld;
    
    shift_register_with_valid #(
        .width    (32),
        .depth    (N)           // Задержка на N тактов
    ) shift_b (
        .clk      (clk),
        .rst      (rst),
        .in_data  (b),
        .in_vld (arg_vld),
        .out_data (b_delayed),
        .out_vld(b_delayed_vld)
    );
    
    //ищу сумму и задержанный b
    reg [31:0] sum1;
    reg        sum1_vld;
    
    always_ff @(posedge clk) begin
        if (rst) begin
            sum1     <= 32'b0;
            sum1_vld <= 1'b0;
        end else begin
            sum1     <= 32'(sqrt_c) + b_delayed;
            sum1_vld <= b_delayed_vld & sqrt_c_vld; //штобы на такт
        end
    end
    
    //новый корень
    isqrt isqrt_2 (
        .clk     (clk),
        .rst     (rst),
        .x_vld   (sum1_vld),
        .x       (sum1),
        .y_vld   (sqrt_b_plus_sqrt_c_vld),
        .y       (sqrt_b_plus_sqrt_c)
    );
    
    //задержка как на рисунке
    wire [31:0] a_delayed;
    wire        a_delayed_vld;
    
    shift_register_with_valid #(
        .width    (32),
        .depth    (2*N + 1)     // Задержка на 2N+1 тактов
    ) shift_a (
        .clk      (clk),
        .rst      (rst),
        .in_data  (a),
        .in_vld (arg_vld),
        .out_data (a_delayed),
        .out_vld(a_delayed_vld)
    );
    
    //еще раз суммируем
    reg [31:0] sum2;
    reg        sum2_vld;
    
    always_ff @(posedge clk) begin
        if (rst) begin
            sum2     <= 32'b0;
            sum2_vld <= 1'b0;
        end else begin
            sum2     <= 32'(sqrt_b_plus_sqrt_c) + a_delayed;
            sum2_vld <= a_delayed_vld & sqrt_b_plus_sqrt_c_vld; // Добавлен суффикс _vld
        end
    end
    logic [15:0] hueta;
    //последний сквирт
    isqrt isqrt_3 (
        .clk     (clk),
        .rst     (rst),
        .x_vld   (sum2_vld),
        .x       (sum2),
        .y_vld   (res_vld),
        .y       (hueta)
    );
assign res = 32'(hueta);
endmodule
