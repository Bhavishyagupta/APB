interface apb_if #(
        parameter DW = 32,
        parameter AW = 5
)
(input pclk, input presetn);

    logic [AW-1 : 0] paddr;
    logic [DW-1 : 0] pwdata;
    logic [SW-1 : 0] pstrb;
    logic [DW-1 : 0] prdata;
    logic pwrite;
    logic pselA;
    logic pselB;
    logic penable;
    logic pslverr;
    logic pready;

clocking drv_cb @(posedge pclk);
    default input #1 output #1;
    input prdata, pslverr, pready;
    output paddr, pwrite, pselA, pselB, penable, pwdata, pstrb;
endclocking 

clocking mon_cb @(posedge pclk);
    default input #2;
    input paddr, pwdata, pstrb, prdata, pwrite, pselA, pselB, penable, pslverr, pready;
endclocking



endinterface