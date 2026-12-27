`timescale 1ns/1ps

module tb_ripple_adder_8bit;
    reg  [7:0] a, b;
    reg        cin;
    wire [7:0] sum;
    wire       cout;

    reg  [8:0] expected;
    integer    i;

    ripple_adder_8bit dut (
        .a(a), .b(b), .cin(cin),
        .sum(sum), .cout(cout)
    );

    task check_case;
        input [7:0] ta, tb;
        input       tcin;
        begin
            a = ta; b = tb; cin = tcin;
            #10;
            expected = ta + tb + tcin;
            if ({cout, sum} !== expected) begin
                $display("FAIL at t=%0t: a=%0d b=%0d cin=%b -> got {%b,%0d}, expected %0d",
                         $time, a, b, cin, cout, sum, expected);
            end else begin
                $display("PASS at t=%0t: %0d + %0d + %b = %0d (cout=%b)",
                         $time, a, b, cin, sum, cout);
            end
        end
    endtask

    initial begin
        $dumpfile("adder.vcd");
        $dumpvars(0, tb_ripple_adder_8bit);

        // Directed test cases
        check_case(8'd0,   8'd0,   1'b0); // 0 + 0
        check_case(8'd255, 8'd1,   1'b0); // 255 + 1 -> sum=0, cout=1
        check_case(8'hFF,  8'h00,  1'b1); // full ripple carry propagation
        check_case(8'd127, 8'd1,   1'b0); // mid-range carry
        check_case(8'hAA,  8'h55,  1'b0); // alternating bits

        // Random test cases
        for (i = 0; i < 15; i = i + 1) begin
            check_case($random & 8'hFF, $random & 8'hFF, $random & 1'b1);
        end

        #20;
        $finish;
    end
endmodule
