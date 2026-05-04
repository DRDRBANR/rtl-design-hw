module float_discriminant #(
    parameter FLEN = 64
)(
    input                     clk,
    input                     rst,

    input                     arg_vld,
    input        [FLEN - 1:0] a,
    input        [FLEN - 1:0] b,
    input        [FLEN - 1:0] c,

    output logic              res_vld,
    output logic [FLEN - 1:0] res,
    output logic              res_negative,
    output logic              err,

    output logic              busy
);

    // 1. Константы
    localparam [FLEN-1:0] FP_FOUR = 64'h4010_0000_0000_0000; // 4.0
    // Безопасное значение для инициализации (чтобы не было NaN)
    localparam [FLEN-1:0] FP_SAFE = 64'h4010_0000_0000_0000; 
    
    // Задержка на операцию (в тактах).
    // Для большинства FPU 3-5 тактов достаточно. Поставим 7 для надежности.
    localparam int OP_DELAY = 7;

    // 2. Внутренние регистры
    logic [FLEN-1:0] ra, rb, rc;          // Входы
    logic [FLEN-1:0] r_b2, r_ac, r_4ac;   // Промежуточные
    logic r_err;
    
    // Счетчик задержки
    logic [3:0] timer;

    // 3. Сигналы модулей
    logic [FLEN-1:0] res_b2, res_ac, res_4ac, res_sub;
    
    // Проверка на NaN/Inf
    wire bad_b2  = &res_b2[62:52];
    wire bad_ac  = &res_ac[62:52];
    wire bad_4ac = &res_4ac[62:52];
    wire bad_sub = &res_sub[62:52];

    // 4. Подключение модулей (Обязательно с CLK/RST)
    f_mult u_mult_b2 ( .clk(clk), .rst(rst), .a(rb), .b(rb),      .res(res_b2) );
    f_mult u_mult_ac ( .clk(clk), .rst(rst), .a(ra), .b(rc),      .res(res_ac) );
    f_mult u_mult_4ac( .clk(clk), .rst(rst), .a(r_ac), .b(FP_FOUR), .res(res_4ac));
    f_sub  u_sub     ( .clk(clk), .rst(rst), .a(r_b2), .b(r_4ac),   .res(res_sub));

    // 5. Конечный автомат
    enum logic [2:0] {
        IDLE,
        STEP_1, // Считаем b^2 и ac
        STEP_2, // Считаем 4ac
        STEP_3, // Вычитаем
        DONE
    } state, next_state;

    // Логика переходов с учетом таймера
    always_comb begin
        next_state = state;
        case (state)
            IDLE: begin
                if (arg_vld) next_state = STEP_1;
            end
            
            STEP_1: begin
                // Ждем, пока таймер досчитает до задержки
                if (timer >= OP_DELAY) next_state = STEP_2;
            end
            
            STEP_2: begin
                if (timer >= OP_DELAY) next_state = STEP_3;
            end
            
            STEP_3: begin
                if (timer >= OP_DELAY) next_state = DONE;
            end
            
            DONE: begin
                next_state = IDLE;
            end
            
            default: next_state = IDLE;
        endcase
    end

    // 6. Секвенциальная логика
    always_ff @(posedge clk) begin
        if (rst) begin
            state   <= IDLE;
            res_vld <= 1'b0;
            res     <= FP_SAFE;
            r_err   <= 1'b0;
            timer   <= '0;
            
            ra <= FP_SAFE; rb <= FP_SAFE; rc <= FP_SAFE;
            r_b2 <= FP_SAFE; r_ac <= FP_SAFE; r_4ac <= FP_SAFE;
        end else begin
            state <= next_state;

            // Управление таймером
            if (state != next_state) begin
                timer <= '0; // Сброс таймера при смене состояния
            end else if (state != IDLE && state != DONE) begin
                timer <= timer + 1'b1; // Счет
            end

            // Захват входов
            if (state == IDLE && arg_vld) begin
                ra <= a;
                rb <= b;
                rc <= c;
                // Проверка входных данных
                if (&a[62:52] || &b[62:52] || &c[62:52]) 
                    r_err <= 1'b1;
                else
                    r_err <= 1'b0;
            end

            // Захват результатов (в момент перехода к следующему шагу)
            case (state)
                STEP_1: begin
                    // Забираем результат в последний момент перед переходом
                    if (timer == OP_DELAY) begin
                        r_b2 <= res_b2;
                        r_ac <= res_ac;
                        if (r_err || bad_b2 || bad_ac) r_err <= 1'b1;
                    end
                end

                STEP_2: begin
                    if (timer == OP_DELAY) begin
                        r_4ac <= res_4ac;
                        if (r_err || bad_4ac) r_err <= 1'b1;
                    end
                end

                STEP_3: begin
                    if (timer == OP_DELAY) begin
                        res <= res_sub;
                        if (r_err || bad_sub) r_err <= 1'b1;
                    end
                end

                DONE: begin
                    res_vld <= 1'b1;
                end
                
                IDLE: begin
                   res_vld <= 1'b0; 
                end
            endcase
        end
    end

    assign busy         = (state != IDLE);
    assign res_negative = res[FLEN-1];
    assign err          = r_err;

endmodule