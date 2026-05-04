module sqrt_formula_distributor
# (
    parameter formula = 1,
              impl    = 1
)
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
    // Implement a module that will calculate formula 1 or formula 2
    // based on the parameter values. The module must be pipelined.
    // It should be able to accept new triple of arguments a, b, c arriving
    // at every clock cycle.
    //
    // The idea of the task is to implement hardware task distributor,
    // that will accept triplet of the arguments and assign the task
    // of the calculation formula 1 or formula 2 with these arguments
    // to the free FSM-based internal module.
    //
    // The first step to solve the task is to fill 03_04 and 03_05 files.
    //
    // Note 1:
    // Latency of the module "formula_1_isqrt" should be clarified from the corresponding waveform
    // or simply assumed to be equal 50 clock cycles.
    //
    // Note 2:
    // The task assumes idealized distributor (with 50 internal computational blocks),
    // because in practice engineers rarely use more than 10 modules at ones.
    // Usually people use 3-5 blocks and utilize stall in case of high load.
    //
    // Hint:
    // Instantiate sufficient number of "formula_1_impl_1_top", "formula_1_impl_2_top",
    // or "formula_2_top" modules to achieve desired performance.


    localparam N_WORKERS = 50;

    //  Указатель раздачи задач (Round-Robin)
    logic [$clog2(N_WORKERS) - 1 : 0] wr_ptr;

    //  Массивы памяти для удержания (latch) аргументов для КАЖДОГО работника
    logic [31:0] a_latched [N_WORKERS];
    logic [31:0] b_latched [N_WORKERS];
    logic [31:0] c_latched [N_WORKERS];

    //  Внутренние шины к работникам
    logic [N_WORKERS - 1 : 0] worker_vld_in;
    logic [N_WORKERS - 1 : 0] worker_vld_out;
    logic [31:0]              worker_res_out [N_WORKERS - 1 : 0];
    
    logic [31:0]              worker_a [N_WORKERS];
    logic [31:0]              worker_b [N_WORKERS];
    logic [31:0]              worker_c [N_WORKERS];

    // Обновление указателя и защелкивание данных 
    always_ff @(posedge clk) begin
        if (rst) begin
            wr_ptr <= '0;
        end else if (arg_vld) begin
            // Запоминаем текущие a, b, c в личный шкафчик работника
            a_latched[wr_ptr] <= a;
            b_latched[wr_ptr] <= b;
            c_latched[wr_ptr] <= c;

            // Двигаем очередь к следующему свободному
            if (wr_ptr == N_WORKERS - 1)
                wr_ptr <= '0;
            else
                wr_ptr <= wr_ptr + 1'b1;
        end
    end

    // Маршрутизация (Демультиплексор)
    always_comb begin
        for (int i = 0; i < N_WORKERS; i++) begin
            worker_vld_in[i] = arg_vld & (wr_ptr == i);
            
         
            // В самый 1-й такт (пришел arg_vld) мы даем данные напрямую со входа.
            // последующие такты (пока FSM считает) мы передаём из регистра.
            worker_a[i] = worker_vld_in[i] ? a : a_latched[i];
            worker_b[i] = worker_vld_in[i] ? b : b_latched[i];
            worker_c[i] = worker_vld_in[i] ? c : c_latched[i];
        end
    end

    // Генерация массива вычислителей 
    generate
        for (genvar i = 0; i < N_WORKERS; i++) begin : workers
            if (formula == 1 && impl == 1) begin : f1_i1
                formula_1_impl_1_top inst (
                    .clk(clk), .rst(rst),
                    .arg_vld(worker_vld_in[i]),
                    .a(worker_a[i]), .b(worker_b[i]), .c(worker_c[i]),
                    .res_vld(worker_vld_out[i]), 
                    .res(worker_res_out[i])
                );
            end
            else if (formula == 1 && impl == 2) begin : f1_i2
                formula_1_impl_2_top inst (
                    .clk(clk), .rst(rst),
                    .arg_vld(worker_vld_in[i]),
                    .a(worker_a[i]), .b(worker_b[i]), .c(worker_c[i]),
                    .res_vld(worker_vld_out[i]), 
                    .res(worker_res_out[i])
                );
            end
            else begin : f2
                formula_2_top inst (
                    .clk(clk), .rst(rst),
                    .arg_vld(worker_vld_in[i]),
                    .a(worker_a[i]), .b(worker_b[i]), .c(worker_c[i]),
                    .res_vld(worker_vld_out[i]), 
                    .res(worker_res_out[i])
                );
            end
        end
    endgenerate

    //Сбор результатов Мультиплексор
    logic        res_vld_comb;
    logic [31:0] res_comb;

    always_comb begin
        res_vld_comb = 1'b0;
        res_comb     = '0;
        for (int i = 0; i < N_WORKERS; i++) begin
            // Так как задержка фиксирована, в 1 такт только 1 валид
            if (worker_vld_out[i]) begin
                res_vld_comb = 1'b1;
                res_comb     = worker_res_out[i];
            end
        end
    end

 
    assign res_vld = res_vld_comb;
    assign res     = res_comb;

endmodule