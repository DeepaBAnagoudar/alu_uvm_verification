module alu_8bit (
    input  [7:0] A,
    input  [7:0] B,
    input  [2:0] opcode,
    output [7:0] result,
    output       zero,
    output       carry
);

    reg [7:0] result_r;
    reg       carry_r;

    wire [8:0] add_ext = {1'b0, A} + {1'b0, B};
    wire [8:0] sub_ext = {1'b0, A} - {1'b0, B};

    always @(*) begin
        carry_r = 1'b0;
        case (opcode)
            3'b000: begin
                result_r = add_ext[7:0];
                carry_r  = add_ext[8];
            end
            3'b001: begin
                result_r = sub_ext[7:0];
                carry_r  = sub_ext[8];
            end
            3'b010: result_r = A & B;
            3'b011: result_r = A | B;
            3'b100: result_r = A ^ B;
            3'b101: result_r = ~A;
            3'b110: result_r = A << B[2:0];
            3'b111: result_r = A >> B[2:0];
            default: result_r = 8'b0;
        endcase
    end

    assign result = result_r;
    assign carry  = carry_r;
    assign zero   = (result_r == 8'b0);

endmodule