module alu_v2
#(
    parameter WIDTH = 8
)
(
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    input  [4:0] op,

    output reg [WIDTH-1:0] result,
    output reg carry,
    output reg overflow,
    output reg negative,
    output reg zero,
    output reg [WIDTH-1:0] mul_high,
    output reg [WIDTH-1:0] div_remainder,
    output reg div_by_zero
);
localparam SHIFT_BITS = (WIDTH <= 1) ? 1 : $clog2(WIDTH);

wire [SHIFT_BITS-1:0] shift_amount;
wire [SHIFT_BITS-1:0] rotate_amount;

assign shift_amount = b[SHIFT_BITS-1:0];
assign rotate_amount = b % WIDTH;

reg [WIDTH:0] temp;
reg [2*WIDTH-1:0] product;
reg signed [2*WIDTH-1:0] signed_a, signed_b;

localparam ADD = 5'b00000; // Addition
localparam SUB = 5'b00001; // Subtraction
localparam AND = 5'b00010; // Bitwise AND
localparam OR  = 5'b00011; // Bitwise OR
localparam XOR = 5'b00100; // Exclusive OR
localparam NOT = 5'b00101; // Bitwise NOT

localparam INC = 5'b00110; // Increment
localparam DEC = 5'b00111; // Decrement
localparam SLT = 5'b01000; // Set Less Than (Signed)
localparam SLTU = 5'b01001; // Set Less Than Unsigned
localparam CMP = 5'b01010; // Compare
localparam LSL = 5'b01011; // Logical Shift Left
localparam RSL = 5'b01100; // Logical Shift Right
localparam ASR = 5'b01101; // Arithmetic Shift Right
localparam ROL = 5'b01110; // Rotate Left
localparam ROR = 5'b01111; // Rotate Right
localparam MUL = 5'b10000; // Unsigned Multiplication
localparam MULS = 5'b10001; // Signed Multiplication
localparam DIVU = 5'b10010; // Unsigned Division
localparam DIV = 5'b10011; // Signed Division

always @(*) begin            
    result = {(WIDTH){1'b0}};   
    temp = {(WIDTH+1){1'b0}};   
    carry = 1'd0;
    overflow = 1'd0;
    mul_high = {WIDTH{1'b0}};
    div_remainder = {WIDTH{1'b0}};
    div_by_zero = 1'b0;
    product = 0;
    signed_a = 0;
    signed_b = 0;             
    case (op)
        ADD:
        begin
            temp = {1'b0,a} + {1'b0,b};
            result   = temp[WIDTH-1:0]; 
            carry    = temp[WIDTH]; 
            overflow = ((a[WIDTH-1] == b[WIDTH-1]) && (a[WIDTH-1] != result[WIDTH-1]));   
        end
        SUB:
        begin
            temp     = ({1'b0, a} + {1'b0, ~b} + 1'b1);
            result   = temp[WIDTH-1:0]; 
            carry    = !temp[WIDTH]; 
            overflow = ((a[WIDTH-1] != b[WIDTH-1]) && (a[WIDTH-1] != result[WIDTH-1]));   
        end
        AND:
            result = a & b;

        OR:
            result = a | b;

        XOR:
            result = a ^ b;

        NOT:
            result = ~a;
        INC:
        begin
            temp = {1'b0,a} + {{WIDTH{1'b0}},1'b1};
            result = temp[WIDTH-1:0];
            carry = temp[WIDTH];
            overflow = (~a[WIDTH-1]) && (a[WIDTH-1] != result[WIDTH-1]);
        end
        DEC:
        begin
            temp = {1'b0,a} + {1'b0,{WIDTH{1'b1}}};
            result = temp[WIDTH-1:0];
            carry = !temp[WIDTH];
            overflow = (a[WIDTH-1]) && (a[WIDTH-1] != result[WIDTH-1]);
        end
        SLT:
        begin
            temp = ({1'b0, a} + {1'b0, ~b} + 1'b1);
            carry = !temp[WIDTH]; 
            overflow = ((a[WIDTH-1] != b[WIDTH-1]) && (a[WIDTH-1] != temp[WIDTH-1]));
            result = (temp[WIDTH-1] == 1'd1)^(overflow);
        end
        SLTU:
        begin
            temp = ({1'b0, a} + {1'b0, ~b} + 1'b1);
            carry = !temp[WIDTH]; 
            result = carry;
        end
        CMP:
        begin
            temp     = ({1'b0, a} + {1'b0, ~b} + 1'b1);
            result   = temp[WIDTH-1:0]; 
            carry    = !temp[WIDTH]; 
            overflow = ((a[WIDTH-1] != b[WIDTH-1]) && (a[WIDTH-1] != result[WIDTH-1]));   
        end
        LSL:
        begin           
            if (b == 0)
            begin
                carry = 0;
                result = a;
            end
            else if (b >= WIDTH)
            begin
                carry = 0;
                result = 0;
            end
            else
            begin
                result = a << shift_amount;
                carry = a[WIDTH-shift_amount];
            end
        end
        RSL:
        begin           
            if (b == 0)
            begin
                carry = 0;
                result = a;
            end
            else if (b >= WIDTH)
            begin
                carry = 0;
                result = 0;
            end
            else
            begin
                result = a >> shift_amount;
                carry = a[shift_amount-1];
            end
        end
        ASR:
        begin           
            if (b == 0)
            begin
                carry = 0;
                result = a;
            end
            else if (b >= WIDTH)
            begin
                carry = 0;
                result = {(WIDTH){a[WIDTH-1]}};
            end
            else
            begin
                result = $signed(a) >>> shift_amount;
                carry = a[shift_amount-1];
            end
        end
        ROL:
        begin
            if(rotate_amount==0)
            begin
                carry = 0;
                result = a;
            end
            else
            begin
                result = (a << rotate_amount) | (a >> (WIDTH - rotate_amount));
                carry = a[WIDTH - rotate_amount];
            end
        end
        ROR:
        begin
            if(rotate_amount==0)
            begin
                carry = 0;
                result = a;
            end
            else
            begin
                result = (a >> rotate_amount) | (a << (WIDTH - rotate_amount));
                carry = a[rotate_amount-1];
            end
        end
        MUL:
        begin
            product = {{WIDTH{1'b0}}, a} * {{WIDTH{1'b0}}, b};
            result = product[WIDTH-1:0];
            mul_high = product[2*WIDTH-1:WIDTH];
            carry = |mul_high;
            overflow = |mul_high;
        end
        MULS:
        begin
            signed_a = {{WIDTH{a[WIDTH-1]}}, a};
            signed_b = {{WIDTH{b[WIDTH-1]}}, b};
            product = signed_a * signed_b;
            result = product[WIDTH-1:0];
            mul_high = product[2*WIDTH-1:WIDTH];
            carry = (mul_high != {WIDTH{result[WIDTH-1]}});
            overflow = carry;
        end
        DIVU:
        begin
            if (b == 0)
            begin
                result = 0;
                div_remainder = 0;
                div_by_zero = 1;
            end
            else
            begin
                result = a / b;
                div_remainder = a % b;
                div_by_zero = 0;
            end
        end
        DIV:
        begin
            if (b == 0)
            begin
                result = 0;
                div_remainder = 0;
                div_by_zero = 1;
            end
            else if ((a == {1'b1, {(WIDTH-1){1'b0}}}) && (b == {WIDTH{1'b1}}))
            begin
                result = a;
                div_remainder = 0;
                div_by_zero = 0;
                overflow = 1;
            end
            else
            begin
                result = $signed(a) / $signed(b);
                div_remainder = $signed(a) % $signed(b);
                div_by_zero = 0;  
            end
        end
        default:
        begin
            result = 0;
            carry = 0;
            overflow = 0;
            mul_high = 0;
            div_remainder = 0;
            div_by_zero = 0;
        end
    endcase

    zero     = (result == {WIDTH{1'b0}}); 
    negative = (result[WIDTH-1] == 1'd1); 
end
endmodule