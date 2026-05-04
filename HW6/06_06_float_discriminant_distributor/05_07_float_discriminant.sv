module float_discriminant (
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

    // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs their discriminant.
    // The resulting value res should be calculated as a discriminant of the quadratic polynomial.
    // That is, res = b^2 - 4ac == b*b - 4*a*c
    //
    // Note:
    // If any argument is not a valid number, that is NaN or Inf, the "err" flag should be set.
    //
    // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
    // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

    
    localparam [FLEN - 1:0] four = 64'h4010_0000_0000_0000;

    
    logic [FLEN - 1:0] b_squared;
    logic [FLEN - 1:0] a_times_c;
    logic [FLEN - 1:0] four_a_c;
    logic [FLEN - 1:0] discriminant_temp;

    
    logic b_squared_vld, a_times_c_vld, four_a_c_vld, sub_vld;
    logic b_squared_busy, a_times_c_busy, four_a_c_busy, sub_busy;

    
    logic b_squared_err, a_times_c_err, four_a_c_err, sub_err;

  
    logic start_b2, start_ac, start_4ac, start_sub;
    logic b2_done, ac_done, four_ac_done, sub_done;

   
    logic [FLEN - 1:0] a_reg, b_reg, c_reg;
    logic [FLEN - 1:0] b_squared_reg, a_times_c_reg, four_a_c_reg;
    logic arg_vld_reg;
    logic calculation_active;

    
    typedef enum logic [2:0] {
        IDLE,
        STEP1,     
        STEP2,      
        STEP3,      
        DONE
    } state_t;

    state_t state, next_state;



    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            a_reg <= '0;
            b_reg <= '0;
            c_reg <= '0;
            arg_vld_reg <= '0;
            calculation_active <= '0;
            b_squared_reg <= '0;
            a_times_c_reg <= '0;
            four_a_c_reg <= '0;
        end else begin
            state <= next_state;
            
           
            if (arg_vld && state == IDLE) begin
                a_reg <= a;
                b_reg <= b;
                c_reg <= c;
                arg_vld_reg <= '1;
                calculation_active <= '1;
            end
            
            
            if (b_squared_vld) begin
                b_squared_reg <= b_squared;
            end
            
            if (a_times_c_vld) begin
                a_times_c_reg <= a_times_c;
            end
            
            if (four_a_c_vld) begin
                four_a_c_reg <= four_a_c;
            end
            
            
            if (state == DONE) begin
                arg_vld_reg <= '0;
                calculation_active <= '0;
            end
        end
    end



    
    f_mult mult_b2 (
        .clk        (clk),
        .rst        (rst),
        .a          (b_reg),
        .b          (b_reg),
        .up_valid   (start_b2),
        .res        (b_squared),
        .down_valid (b_squared_vld),
        .busy       (b_squared_busy),
        .error      (b_squared_err)
    );

    
    f_mult mult_ac (
        .clk        (clk),
        .rst        (rst),
        .a          (a_reg),
        .b          (c_reg),
        .up_valid   (start_ac),
        .res        (a_times_c),
        .down_valid (a_times_c_vld),
        .busy       (a_times_c_busy),
        .error      (a_times_c_err)
    );

    
    f_mult mult_4ac (
        .clk        (clk),
        .rst        (rst),
        .a          (four),
        .b          (a_times_c_reg),
        .up_valid   (start_4ac),
        .res        (four_a_c),
        .down_valid (four_a_c_vld),
        .busy       (four_a_c_busy),
        .error      (four_a_c_err)
    );

    
    f_sub sub_disc (
        .clk        (clk),
        .rst        (rst),
        .a          (b_squared_reg),
        .b          (four_a_c_reg),
        .up_valid   (start_sub),
        .res        (discriminant_temp),
        .down_valid (sub_vld),
        .busy       (sub_busy),
        .error      (sub_err)
    );

    
    assign b2_done = b_squared_vld;
    assign ac_done = a_times_c_vld;
    assign four_ac_done = four_a_c_vld;
    assign sub_done = sub_vld;



    always_comb begin
        next_state = state;
        start_b2 = '0;
        start_ac = '0;
        start_4ac = '0;
        start_sub = '0;
        
        case (state)
            IDLE: begin
                if (arg_vld_reg) begin
                    next_state = STEP1;
                end
            end
            
            STEP1: begin
                
                start_b2 = '1;
                start_ac = '1;
                
                
                if (b2_done && ac_done) begin
                    next_state = STEP2;
                end
            end
            
            STEP2: begin
                
                start_4ac = '1;
                
                if (four_ac_done) begin
                    next_state = STEP3;
                end
            end
            
            STEP3: begin
                
                start_sub = '1;
                
                if (sub_done) begin
                    next_state = DONE;
                end
            end
            
            DONE: begin
                next_state = IDLE;
            end
        endcase
    end



    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            res_vld <= '0;
            res <= '0;
            res_negative <= '0;
            err <= '0;
        end else begin
            if (state == STEP3 && sub_vld) begin
                res_vld <= '1;
                res <= discriminant_temp;
                res_negative <= discriminant_temp[FLEN - 1];
                
                
                err <= b_squared_err || a_times_c_err || four_a_c_err || sub_err;
            end else begin
                res_vld <= '0;
            end
        end
    end



    always_comb begin
        busy = (state != IDLE) || 
               b_squared_busy || a_times_c_busy || 
               four_a_c_busy || sub_busy ||
               calculation_active;
    end

endmodule