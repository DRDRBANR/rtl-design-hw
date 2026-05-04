module float_discriminant_distributor (
    input                           clk,
    input                           rst,

    input                           arg_vld,
    input        [FLEN - 1:0]       a,
    input        [FLEN - 1:0]       b,
    input        [FLEN - 1:0]       c,

    output logic                    res_vld,
    output logic [FLEN - 1:0]       res,
    output logic                    res_negative,
    output logic                    err,

    output logic                    busy
);

    // Task:
    //
    // Implement a module that will calculate the discriminant based
    // on the triplet of input number a, b, c. The module must be pipelined.
    // It should be able to accept a new triple of arguments on each clock cycle
    // and also, after some time, provide the result on each clock cycle.
    // The idea of the task is similar to the task 04_11. The main difference is
    // in the underlying module 03_08 instead of formula modules.
    //
    // Note 1:
    // Reuse your file "03_08_float_discriminant.sv" from the Homework 03.
    //
    // Note 2:
    // Latency of the module "float_discriminant" should be clarified from the waveform.

    localparam L = 15;
    logic [FLEN-1:0] a_reg [L];
    logic [FLEN-1:0] b_reg [L];
    logic [FLEN-1:0] c_reg [L];


    logic fd_arg_vld   [L];
    logic fd_busy      [L];
    logic fd_res_vld   [L];
    logic fd_err       [L];
    logic [FLEN-1:0] fd_res [L];

    logic [$clog2(L)-1:0] wr_ptr;
    logic [$clog2(L)-1:0] rd_ptr;

    genvar i;
    generate
        for (i = 0; i < L; i++) begin : FD_ARRAY
            float_discriminant fd_inst (
                .clk          (clk),
                .rst          (rst),
                .arg_vld      (fd_arg_vld[i]),
                .a            (a_reg[i]),
                .b            (b_reg[i]),
                .c            (c_reg[i]),
                .res_vld      (fd_res_vld[i]),
                .res          (fd_res[i]),
                .res_negative (/* unused */),
                .err          (fd_err[i]),
                .busy         (fd_busy[i])
            );
        end
    endgenerate


    integer k;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr <= '0;
            for (k = 0; k < L; k++) begin
                fd_arg_vld[k] <= 1'b0;
            end
        end else begin
            // по умолчанию: не стартуем FD
            for (k = 0; k < L; k++) begin
                fd_arg_vld[k] <= 1'b0;
            end

            if (arg_vld && !busy) begin
                a_reg[wr_ptr] <= a;
                b_reg[wr_ptr] <= b;
                c_reg[wr_ptr] <= c;

                fd_arg_vld[wr_ptr] <= 1'b1;

                // следующий FD
                if (wr_ptr == L-1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;
            end
        end
    end


    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            rd_ptr       <= '0;
            res_vld      <= 1'b0;
            res          <= '0;
            res_negative <= 1'b0;
            err          <= 1'b0;
        end else begin
            res_vld <= 1'b0;

            if (fd_res_vld[rd_ptr]) begin
                res_vld      <= 1'b1;
                res          <= fd_res[rd_ptr];
                res_negative <= fd_res[rd_ptr][FLEN-1];
                err          <= fd_err[rd_ptr];


                if (rd_ptr == L-1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end

    assign busy = fd_busy[wr_ptr];

endmodule
