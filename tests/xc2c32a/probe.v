// Resource probes only. No bitstream: CDC, recovery/removal and pulse
// timing are deliberately outside this area experiment.
module probe(
    input sig, arm, sck, cfg_n,
    output sdo
`ifdef TIMING_PATH
    , input refclk, output reg start, output reg stop, output cap
`endif
`ifdef SELECT_PATH
    , input mosi, peer, rf_ref, out_src, gps_pps, ext_mon, en, trigg,
    output fwd, term
`ifdef CHANNEL_A
    , input rf_div, output rf_ce
`endif
`endif
);
    localparam WIDTH = `COUNT_WIDTH;
    reg [WIDTH-1:0] count, snapshot;
    reg [3:0] index;

`ifdef SELECT_PATH
    // Configuration is shifted only while acquisition is disabled.
    // First rising SCK samples the command, 0 = write, 1 = read.
    reg commanded, reading;
    reg [7:0] settings;
    always @(posedge sck or posedge cfg_n)
        if (cfg_n) begin
            commanded <= 0;
            reading <= 0;
        end else if (!commanded) begin
            commanded <= 1;
            reading <= mosi;
        end

    always @(posedge sck)
        if (!cfg_n && commanded && !reading)
            settings <= {settings[6:0], mosi};

    reg [2:0] divider;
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
    // Peer forward is inverted relative to the SMA in direct mode.
    wire gated_in = !settings[5] || !peer;
    wire ready = arm && en && trigg;
    reg peer_seen;
    always @(negedge peer or negedge ready)
        if (!ready) peer_seen <= 0;
        else peer_seen <= 1;
    wire eligible = gated_in && (!settings[6] || peer_seen);
    wire read_reset = !reading;
`else
    wire event_clk = !sig;
    wire gated_in = 1'b1;
    wire ready = arm;
`ifdef TIMING_PATH
    wire eligible = 1'b1;
`endif
    wire read_reset = cfg_n;
`endif

`ifdef TIMING_PATH
    // Hold START until rearm. STOP and CAP share a reference edge.
    reg pending;
    always @(posedge event_clk or negedge ready)
        if (!ready) start <= 0;
        else if (eligible) start <= 1;
    always @(posedge refclk or negedge ready)
        if (!ready) begin
            pending <= 0;
            stop <= 0;
        end else begin
            pending <= start;
            stop <= pending;
        end
    assign cap = stop;
    wire capture = ready && eligible && !start;
`else
    // Baseline: transparent sampling window, no first-edge detection.
    wire capture = ready;
`endif

    // Snapshot identifies this event by its zero-based sequence number.
    // Modulo differences are valid only for fewer than 2^WIDTH edges.
    always @(posedge event_clk) begin
        if (gated_in) count <= count + 1'b1;
        if (capture) snapshot <= count;
    end

    always @(negedge sck or posedge read_reset)
        if (read_reset) index <= 0;
        else index <= index + 1'b1;
    // Leading dummy bit in baseline. Bit 0 follows the command in SELECT_PATH.
    wire [15:0] data = {snapshot, 1'b0};
    assign sdo = data[index];
endmodule
