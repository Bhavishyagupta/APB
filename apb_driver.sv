class apb_driver extends uvm_driver #(apb_packet);
    `uvm_component_utils(apb_driver)

    virtual apb_if vif;

    function new(string name="", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual apb_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Interface Not Retrieved")
    endfunction

    task run_phase(uvm_phase phase);
        wait_for_reset();
        forever begin
            seq_item_port.get_next_item(req);
            drive_dut(req);
            seq_item_port.item_done(rsp);
        end
    endtask

    task wait_for_reset();
        do begin
            vif.paddr <= 0;
            vif.pwrite <= 0;
            vif.psel <= 0;
            vif.penable <= 0;
            vif.pwdata <= 0;
            vif.pstrb <= 0;
            @(vif.drv_cb);
        end while (!vif.presetn);
        @(vif.drv_cb); // clean cycle
    endtask


    task drive_dut(apb_packet req); // 3 states - IDLE, SETUP, ACCESS
        begin
            @(vif.drv_cb);

            if(req.pselA) vif.pselA <= 1;
            else if(req.pselB) vif.pselB <= 1;
            
            vif.paddr <= req.paddr;
            vif.pwrite <= req.pwrite;
            vif.penable <= 0;

            if(req.pwrite) begin
                vif.pwdata <= req.pwdata;
                vif.pstrb <= req.pstrb;
            end else vif.pstrb <= 0;


            @(vif.drv_cb);
            vif.penable <= 1;

            while(!vif.pready) begin
                @(vif.drv_cb);
            end

            //optional to check - but only for mointor makes sense
            if(vif.pready && (vif.pselA || vif.pselB) && vif.penable) begin
                if(!vif.pwrite) begin
                    rsp.prdata <= vif.prdata;
                    rsp.pslverr <= vif.pslverr;     
                end
            end

            @(vif.drv_cb);
            vif.pselA <= 0;
            vif.pselB <= 0;
            vif.penable <= 0;
        end
    endtask
endclass