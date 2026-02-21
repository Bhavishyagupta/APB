class apb_packet extends uvm_sequence_item;
    `uvm_object_utils(apb_packet)

    rand bit [AW-1 : 0] paddr;
    rand bit [DW-1 : 0] pwdata;
    rand bit [SW-1 : 0] pstrb;
    rand bit [DW-1 : 0] prdata;
    rand bit pwrite;
    rand bit pselA;
    rand bit pselB;

    `uvm_object_utils_begin
        `uvm_field_int(paddr, UVM_ALL_ON)
        `uvm_field_
    `uvm_object_utils_end


    function new(string name);
        super.new(name);
    endfunction


endclass