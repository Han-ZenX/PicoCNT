`timescale 1ns/1ps
module frontend_tb;
    reg sig = 0, arm = 0, en = 0, trigg = 0, peer = 0, refclk = 0;
    reg cfg_n = 1, mosi = 0, sck = 1, rf_div = 0;
    wire count_out, start, stop, cap, fwd, term;
`ifdef CHANNEL_A
    wire rf_ce;
`endif
    integer edges = 0, starts = 0, errors = 0;
    integer baseline;

    frontend dut(
        .sig(sig), .arm(arm), .en(en), .trigg(trigg), .peer(peer),
        .refclk(refclk), .cfg_n(cfg_n), .mosi(mosi), .sck(sck),
        .rf_ref(1'b0), .out_src(1'b0), .gps_pps(1'b0), .ext_mon(1'b0),
        .count_out(count_out), .start(start), .stop(stop), .cap(cap),
        .fwd(fwd), .term(term)
`ifdef CHANNEL_A
        , .rf_div(rf_div), .rf_ce(rf_ce)
`endif
    );
    always @(posedge count_out) edges = edges + 1;
    always @(posedge start) starts = starts + 1;
    always #120.833 refclk = !refclk;

    task check;
        input ok;
        begin
            if (ok !== 1'b1) begin
                $display("FAIL at %t", $time);
                errors = errors + 1;
            end
        end
    endtask
    task configure;
        input [8:0] bits;
        integer i;
        begin
            arm = 0;
            cfg_n = 0;
            for (i = 8; i >= 0; i = i - 1) begin
                #25 sck = 0;
                mosi = bits[i];
                #25 sck = 1;
            end
            #25 cfg_n = 1;
            baseline = edges;
        end
    endtask
    task pulse;
        begin
            #10 sig = 1;
            #10 sig = 0;
        end
    endtask
    task rearm;
        begin
            arm = 1;
            #10 trigg = 1;
            #10 trigg = 0;
        end
    endtask

    initial begin
        #10 en = 1;
        configure(0);
        repeat (10) pulse;
        check(edges - baseline == 10 && starts == 0);
        rearm;
        pulse;
        check(start && !stop);
        repeat (25) pulse;
        check(stop && cap && starts == 1);
        arm = 0;
        repeat (10) pulse;
        check(!start && !cap && edges - baseline == 46);
        rearm;
        repeat (5) pulse;
        check(starts == 2 && edges - baseline == 51);

        configure(9'h008);
        repeat (80) pulse;
        #1 check(edges - baseline == 10);
        peer = 1;
        configure(9'h020);
        repeat (5) pulse;
        peer = 0;
        repeat (5) pulse;
        #10 sig = 1;
        #5 peer = 1;
        #1 check(count_out);
        #4 sig = 0;
        repeat (5) pulse;
        check(edges - baseline == 6);

        configure(9'h140);
        rearm;
        pulse;
        check(!start);
        peer = 0;
        pulse;
        check(start);
        // Same physical input: wait for the inverted rising SMA edge,
        // then stop on the next falling SMA edge (peer rising).
        configure(9'h141);
        rearm;
        #10 peer = 1;
        #10 check(!start);
        peer = 0;
        #10 check(!start);
        peer = 1;
        #10 check(start);
`ifdef CHANNEL_A
        configure(9'h006);
        #10 rf_div = 1;
        #10 check(term && rf_ce && edges - baseline == 1);
`endif
        if (!errors) $display("PASS frontend");
        $finish;
    end
endmodule
