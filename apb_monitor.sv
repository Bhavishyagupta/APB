class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)

    virtual apb_if vif;
    uvm_analsyis_port #(apb_packet) ap;
    apb_packet req;

    function new(string name="", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual apb_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Interface not retrieved")
        ap = new("ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        wait_for_reset();
        forever begin
            @(vif.mon_cb);
            if(vif.pready && vif.penable && (vif.pselA || vif.pselB)) begin
                req = apb_packet::type_id::create("Monitor_Packet");
                
                req.pwrite <= vif.pwrite;
                req.paddr <= vif.paddr;
                req.pselA <= vif.pselA;
                req.pselB <= vif.pselB;
                req.penable <= vif.penable; // not required actually - handshaking signal
                req.pslverr <= vif.pslverr;

                if(!vif.pwrite) begin
                    req.prdata <= vif.prdata;
                end else if(vif.pwrite) begin
                    req.pwdata <= vif.pwdata;
                    req.strb < = vif.pstrb;
                end

                ap.write(req);
            end
        end
    endtask

    task wait_for_reset();
        while(!vif.presetn) @(vif.mon_cb);
        @(vif.mon_cb);
    endtask

endclass