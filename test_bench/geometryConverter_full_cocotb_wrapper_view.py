
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from cocotb_test.simulator import run
from scipy import io 




async def reset_dut(dut, cycles=2):
    dut.rst.value = 1
    for _ in range(cycles):
        await RisingEdge(dut.clk)
    dut.rst.value = 0


def start_clock(dut, period_ns=10):
    return Clock(dut.clk, period_ns, unit="ns").start()


async def set_register(dut):
    for i in range(15):
        dut.reg_address.value = 100 + i
        dut.reg_data.value = 2000 + i*80
        dut.reg_valid.value = 1
        await RisingEdge(dut.clk)
    dut.reg_valid.value = 0

    await RisingEdge(dut.clk)
    for i in range(50):
        dut.reg_address.value = 0x3000 + i*2
        dut.reg_data.value = 40
        dut.reg_valid.value = 1

        await RisingEdge(dut.clk)

    dut.reg_valid.value = 0
    await RisingEdge(dut.clk)


    for i in range(50):
        dut.reg_address.value = 0x3000 + i*2 + 1
        dut.reg_data.value = -300
        dut.reg_valid.value = 1
        await RisingEdge(dut.clk)

    dut.reg_valid.value = 0
    await RisingEdge(dut.clk)

async def send_data(dut):
    ret = []
    for i in range(15):
        dut.s_klmdigits_wen.value = 1
        dut.s_klmdigits_layer.value = i
        dut.s_klmdigits_channel.value = i
        await RisingEdge(dut.clk)

    dut.s_klmdigits_wen.value = 0
    dut.s_klmdigits_layer.value = 0
    dut.s_klmdigits_channel.value = 0
    await RisingEdge(dut.clk)

    

@cocotb.test()
async def test_geometryConverter_full_cocotb_wrapper(dut):
    print("cocotb Running test_geometryConverter_full_cocotb_wrapper")
    cocotb.start_soon(start_clock(dut))
    await reset_dut(dut)
    print("Reset complete, starting test")

    await set_register(dut)

    await send_data(dut)

    dut.m_geo_hit1d_ready.value = 1
    data_counter = 0
    for _ in range(100):

        if random.random() < 0.5:
            dut.m_geo_hit1d_ready.value = 0
        else:
            dut.m_geo_hit1d_ready.value = 1

        if dut.m_geo_hit1d_valid.value == 1 and dut.m_geo_hit1d_ready.value == 1:
            print(f"Received data i = {data_counter}:  {dut.m_geo_hit1d_x.value.signed_integer}, {dut.m_geo_hit1d_y.value.signed_integer}")
            data_counter += 1
        await RisingEdge(dut.clk)

    print("cocotb run complete" )

def geometryConverter_full_cocotb_wrapper():
    run(
        vhdl_sources=[
        
            "src/geometry_converter/geometryConverter_full_cocotb_wrapper_view.vhd",
            "src/axistream/axi_fifo.vhd",
            "src/axistream/axi_fifo_cl.vhd",
            "src/axistream/axi_fifo_view.vhd",
            "src/ram/bram_sdp_cc.vhd",
            "src/ram/ram_32.vhd",
            "src/ram/ram_32_view.vhd",
            "src/ram/ram_32_s.vhd",
            "src/geometry_converter/geometryConverter_full_view.vhd",
            "src/geometry_converter/geometryConverter_full.vhd",
            "src/axistream/axi_stream_32.vhd",
            "src/axistream/axi_stream_32_base.vhd",
            "src/axistream/axi_stream_32_view.vhd",
            "src/axistream/axi_stream_32s.vhd",
            "src/registers_multi_cycle/registers_multi_cycle.vhd",
            "src/geometry_converter/geometryConverter_full_register_pkg.vhd",
            "src/geometry_converter/hit1d_pack.vhd",
            "src/geometry_converter/serialize_pac.vhd",

        ],
        toplevel="geometryConverter_full_cocotb_wrapper_view".lower(),
        module=os.path.splitext(os.path.basename(__file__))[0],
        simulator=os.getenv("SIM", "ghdl"),
        compile_args=["--std=19"],
        sim_args=["--wave=geometryConverter_full_cocotb_wrapper_view.ghw"],
    )
    print("Test completed")

if __name__ == "__main__":
    geometryConverter_full_cocotb_wrapper()
