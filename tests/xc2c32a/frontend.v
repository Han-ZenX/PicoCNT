// Area and waveform model for MCU counting. P30 now drives COUNT, not SDO.
// Disable acquisition and discard timer counts while changing configuration.
module frontend(
    input sig, arm, sck, cfg_n, refclk, mosi, peer, rf_ref, out_src,
    input gps_pps, ext_mon, en, trigg,
    output fwd, term, count_out, cap,
    output reg start, stop
`ifdef CHANNEL_A
    , input rf_div, output rf_ce
`endif
);
    // Write nine bits MSB first. The last nine clocks define the configuration.
    reg [8:0] settings = 0;
    always @(posedge sck)
        if (!cfg_n) settings <= {settings[7:0], mosi};

    reg [2:0] divider = 0;
    always @(negedge sig) divider <= divider + 1'b1;
    assign fwd = settings[3] ? divider[2] : sig;
    reg source;
    always @* begin
        case (settings[2:0])
            1: source = peer;
            2: source = rf_ref;
            3: source = out_src;
            4: source = gps_pps;
            5: source = ext_mon;
`ifdef CHANNEL_A
            6: source = rf_div;
`endif
            default: source = fwd;
        endcase
    end
`ifdef CHANNEL_A
    assign rf_ce = settings[2:0] == 6;
    assign term = settings[7] | rf_ce;
`else
    assign term = settings[7];
`endif
    wire event_clk = source ^ settings[4];
    // Peer is inverted relative to its SMA in direct mode. Only change
    // the gate while the clock is low to avoid manufacturing extra edges.
    reg gate_open;
    always @* begin
        if (!event_clk) gate_open = !settings[5] || !peer;
    end
    assign count_out = event_clk && gate_open;

    // Arm before START_MEAS. A short TRIGG is sufficient. Keep ARM high
    // through TDC completion. Rearming never interrupts the count clock.
    wire enabled = arm && en;
    reg triggered;
    always @(posedge trigg or negedge enabled)
        if (!enabled) triggered <= 0;
        else triggered <= 1;

    wire peer_edge = peer ^ settings[8];
    reg peer_seen;
    always @(posedge peer_edge or negedge triggered)
        if (!triggered) peer_seen <= 0;
        else peer_seen <= 1;

    always @(posedge count_out or negedge triggered)
        if (!triggered) start <= 0;
        else if (!settings[6] || peer_seen) start <= 1;

    // START also captures the MCU edge count. CAP timestamps the same
    // reference cycle as STOP, so the fine interval must be subtracted.
    reg pending;
    always @(posedge refclk or negedge triggered)
        if (!triggered) begin
            pending <= 0;
            stop <= 0;
        end else begin
            pending <= start;
            stop <= pending;
        end
    assign cap = stop;
endmodule
