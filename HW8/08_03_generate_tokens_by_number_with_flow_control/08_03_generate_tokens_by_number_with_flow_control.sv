//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module generate_tokens_by_number_with_flow_control
#(
    WIDTH = 4
)
(
    input                 clk,
    input                 rst,

    input                 up_valid,
    output                up_ready,
    input  [WIDTH-1 : 0]  n_tokens,

    output                down_valid,
    input                 down_ready,
    output                down_token
);

    // Task:
    // Implement a module that recive an integer N_tokens and generate N_tokens pulses. The module must use signals valid-ready for
    // transfer tokens.
// Счетчик оставшихся токенов для выдачи
    reg [WIDTH-1:0] cnt;

    // Формирование выходных данных
    // Выход валиден всегда, когда cnt > 0
    assign down_valid = (cnt > 0);
    
    // прижимаем к 0, если данные не валидны.
    assign down_token = down_valid ? 1'b1 : 1'b0;

    // Управление входным потоком
    // Флаг того, что в текущем такте мы отдаем последний токен из пачки
    wire finish_current = down_valid && down_ready && (cnt == 1);
    
    // Модуль готов принять новую команду n_tokens, если: он свободен (cnt == 0) ИЛИ он прямо сейчас завершает выдачу последней единицы (finish_current)
    assign up_ready = (cnt == 0) || finish_current;

    // Логика счетчика 
    wire up_hs   = up_valid && up_ready;
    wire down_hs = down_valid && down_ready;

    always @(posedge clk) begin
        if (rst) begin
            cnt <= '0;
        end else begin
            
            // нулевая задержка между пакетами.
            if (up_hs) begin
                cnt <= n_tokens;
            end else if (down_hs) begin
                cnt <= cnt - 1'b1;
            end
        end
    end

endmodule
