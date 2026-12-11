
`timescale 1ns / 1ps

module Vending_machine(clk, rst, cancel, sel, money, balance,
                       CHOCKLATE_1, CHOCKLATE_2, CHOCKLATE_3);

input clk;
input rst;
input cancel;
input [3:0] sel;
input [1:0] money;

output reg [1:0] balance;
output reg [1:0] CHOCKLATE_1;
output reg [1:0] CHOCKLATE_2;
output reg [1:0] CHOCKLATE_3;

parameter A = 2'b00;  // ₹0
parameter B = 2'b01;  // ₹5
parameter C = 2'b10;  // ₹10
parameter D = 2'b11;  // ₹15

reg [1:0] pstate;
reg [1:0] available_amount;

always @(*) begin
    available_amount = pstate;

    if (pstate == A) begin
        case (money)
            2'b01:   available_amount = B;  // ₹5
            2'b10:   available_amount = C;  // ₹10
            2'b11:   available_amount = D;  // ₹15
            default: available_amount = A;  // ₹0
        endcase
    end
end

always @(posedge clk) begin
    if (rst) begin
        pstate      <= A;
        balance     <= 0;
        CHOCKLATE_1 <= 0;
        CHOCKLATE_2 <= 0;
        CHOCKLATE_3 <= 0;
    end
    else begin
        pstate <= available_amount;
        balance     <= 0;
        CHOCKLATE_1 <= 0;
        CHOCKLATE_2 <= 0;
        CHOCKLATE_3 <= 0;

        case (available_amount)
            A: begin
                pstate <= A;
            end

            B: begin  // ₹5 available
                if (cancel) begin
                    balance <= 2'b01;       // ₹5 refund
                    pstate  <= A;
                end
                else if (sel == 4'd1) begin
                    CHOCKLATE_1 <= 1;       // One ₹5 chocolate
                    pstate      <= A;
                end
            end

            C: begin  // ₹10 available
                if (cancel) begin
                    balance <= 2'b10;       // ₹10 refund
                    pstate  <= A;
                end
                else if (sel == 4'd2) begin
                    CHOCKLATE_2 <= 1;       // One ₹10 chocolate
                    pstate      <= A;
                end
                else if (sel == 4'd3) begin
                    CHOCKLATE_1 <= 1;       // One ₹5 chocolate
                    balance     <= 2'b01;   // ₹5 change
                    pstate      <= A;
                end
                else if (sel == 4'd4) begin
                    CHOCKLATE_1 <= 2;       // Two ₹5 chocolates
                    pstate      <= A;
                end
            end

            D: begin  // ₹15 available
                if (cancel) begin
                    balance <= 2'b11;       // ₹15 refund
                    pstate  <= A;
                end
                else if (sel == 4'd5) begin
                    CHOCKLATE_3 <= 1;       // One ₹15 chocolate
                    pstate      <= A;
                end
                else if (sel == 4'd6) begin
                    CHOCKLATE_1 <= 1;       // One ₹5 chocolate
                    CHOCKLATE_2 <= 1;       // One ₹10 chocolate
                    pstate      <= A;
                end
                else if (sel == 4'd7) begin
                    CHOCKLATE_2 <= 1;       // One ₹10 chocolate
                    balance     <= 2'b01;   // ₹5 change
                    pstate      <= A;
                end
                else if (sel == 4'd8) begin
                    CHOCKLATE_1 <= 2;       // Two ₹5 chocolates
                    balance     <= 2'b01;   // ₹5 change
                    pstate      <= A;
                end
                else if (sel == 4'd9) begin
                    CHOCKLATE_1 <= 3;       // Three ₹5 chocolates
                    pstate      <= A;
                end
                else if (sel == 4'd10) begin
                    CHOCKLATE_1 <= 1;       // One ₹5 chocolate
                    balance     <= 2'b10;   // ₹10 change
                    pstate      <= A;
                end
            end
        endcase
    end
end

endmodule
