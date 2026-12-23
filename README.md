# Bộ vi xử lý ARM đơn chu kỳ (Single-Cycle ARM Processor) trên FPGA ZedBoard (Zynq-7000)

<p align="center">
  <img src="docs/zedboard.jpg" alt="ZedBoard Zynq-7000 Development Board" width="600"/>
</p>

Đồ án cuối kỳ môn **Thực hành Thiết kế Số**: Mô hình hóa mức RTL bằng **VHDL**, mô phỏng chức năng (Behavioral Simulation), tổng hợp, thực thi (Place & Route), phân tích thời gian và kiểm thử thực tế trên bo mạch **ZedBoard (XC7Z020CLG484-1)** bằng **Vivado 2022.1**.

---

## 1. Tập lệnh ARM hỗ trợ (Subset ARM 32-bit ISA)

Bộ vi xử lý hỗ trợ đầy đủ 7 lệnh cơ bản (và mở rộng hỗ trợ cập nhật cờ `S` + nhảy có điều kiện `BNE/BEQ/...`):

| Nhóm lệnh | Lệnh hỗ trợ | Ghi chú |
| :--- | :--- | :--- |
| **Xử lý dữ liệu (Data-processing)** | `ADD`, `SUB`, `AND`, `ORR` | Hỗ trợ cả toán hạng thanh ghi và hằng số tức thì 8-bit (`Src2`), không dịch bit; hỗ trợ cờ `N, Z, C, V` |
| **Truy cập bộ nhớ (Memory Access)** | `LDR`, `STR` | Hỗ trợ độ lệch tức thì dương 12-bit (`U = 1`) |
| **Điều khiển luồng (Branch)** | `B` (và `BNE`, `BEQ`, ...) | Nhảy tương đối qua `PC + 8` với offset 24-bit có dấu dịch trái 2 bit |

---

## 2. Cấu trúc thư mục dự án

```text
.
├── rtl/                        # Mã nguồn RTL viết bằng VHDL
│   ├── flopr.vhd               # Thanh ghi PC (reset bất đồng bộ)
│   ├── adder.vhd               # Bộ cộng 32-bit (PCPlus4, PCPlus8)
│   ├── mux2.vhd                # Bộ đa hợp 2:1 (generic width)
│   ├── regfile.vhd             # Tập thanh ghi 16 x 32-bit (R15 đọc PC+8)
│   ├── extend.vhd              # Mở rộng immediate (8-bit, 12-bit, 24-bit << 2)
│   ├── alu.vhd                 # ALU 32-bit (ADD, SUB, AND, ORR) + cờ NZCV
│   ├── decoder.vhd             # Main Decoder, ALU Decoder, PC Logic
│   ├── condlogic.vhd           # Thanh ghi cờ NZCV & kiểm tra điều kiện
│   ├── controller.vhd          # Control Unit (Decoder + CondLogic)
│   ├── datapath.vhd            # Datapath hoàn chỉnh
│   ├── arm.vhd                 # Lõi CPU ARM đơn chu kỳ
│   ├── imem.vhd                # Bộ nhớ lệnh (ROM 64 x 32-bit, nạp từ memfile.dat)
│   ├── dmem.vhd                # Bộ nhớ dữ liệu (RAM 64 x 32-bit + cổng đọc debug)
│   ├── top.vhd                 # Tích hợp ARM + IMEM + DMEM
│   └── zedboard_top.vhd        # Wrapper giao tiếp phần cứng ZedBoard (CLK, BTNC, SW, LED)
├── asm/
│   └── test_program.s          # Chương trình hợp ngữ ARM kiểm thử + bảng mã máy
├── sim/
│   ├── memfile.dat             # Mã máy Hex 32-bit nạp vào IMEM
│   └── tb_top.vhd              # Testbench tự động kiểm tra chức năng
├── constraints/
│   └── zedboard_arm.xdc        # Ràng buộc chân I/O & xung nhịp 100 MHz cho ZedBoard
├── scripts/
│   └── build_vivado.tcl        # Script Tcl tự động tạo project, Synth, Impl & xuất Bitstream
├── reports/
│   ├── utilization_impl.rpt    # Báo cáo tài nguyên phần cứng sau Implementation
│   └── timing_summary_impl.rpt # Báo cáo phân tích thời gian (STA)
└── docs/
    ├── zedboard.jpg            # Hình ảnh bo mạch ZedBoard (Zynq-7000)
    └── arm_circuit_diagram.html # Sơ đồ khối mạch tương tác (CPU ARM, ZedBoard, Control Unit)
```

---

## 3. Chương trình hợp ngữ kiểm thử (`asm/test_program.s`)

Chương trình kiểm thử gồm 18 lệnh, bao phủ toàn bộ 7 lệnh bắt buộc, đọc `R15`, vòng lặp có điều kiện và truy xuất mảng trong `DMEM`:
1. Tính tổng vòng lặp `5 + 4 + 3 + 2 + 1 = 15 (0x0F)` bằng `ADD`, `SUBS`, `BNE` → ghi vào `DMEM[0]`.
2. Thực hiện `ORR` tức thì (`0x0F | 0xA0 = 0xAF`) → ghi vào `DMEM[1]`.
3. Thực hiện `AND` tức thì (`0xAF & 0x3C = 0x2C`) → ghi vào `DMEM[2]`.
4. Đọc lại từ `DMEM` bằng `LDR`, thực hiện `AND`, `ORR`, `SUB` dạng thanh ghi (`0xAF - 0x2C = 0x83`) → ghi vào `DMEM[3]`.
5. Dừng chương trình tại vòng lặp vô hạn `B DONE` (`PC = 0x44`).

---

## 4. Kết quả mô phỏng & Tổng hợp trên ZedBoard (`xc7z020clg484-1`)

### Mô phỏng chức năng (Vivado 2022.1 `xsim`)
Testbench `sim/tb_top.vhd` tự động kiểm tra 4 lần ghi `DMEM` và xác nhận **PASS 100%**:
- `DMEM[0]` (`0x00`) = `0x0000000F` (15)
- `DMEM[1]` (`0x04`) = `0x000000AF` (175)
- `DMEM[2]` (`0x08`) = `0x0000002C` (44)
- `DMEM[3]` (`0x0C`) = `0x00000083` (131)
- CPU dừng ổn định tại `PC = 0x44`.

### Tài nguyên phần cứng (Post-Implementation Utilization)
| Tài nguyên | Đã sử dụng | Tổng có sẵn (XC7Z020) | Tỷ lệ (%) |
| :--- | :---: | :---: | :---: |
| **Slice LUTs** | 300 (216 Logic + 84 Dist. RAM) | 53,200 | 0.56% |
| **Flip-Flops (FFs)** | 43 | 106,400 | 0.04% |
| **Bonded IOs** | 18 | 200 | 9.00% |
| **Block RAMs (BRAM)** | 0 | 140 | 0.00% |

---

## 5. Hướng dẫn chạy Vivado & Kiểm thử trên ZedBoard

### Tạo project, tổng hợp và xuất Bitstream tự động
Mở PowerShell tại thư mục gốc dự án và chạy:
```powershell
& "C:\Xilinx\Vivado\2022.1\bin\vivado.bat" -mode batch -source scripts/build_vivado.tcl
```

### Nạp & kiểm thử trên ZedBoard
1. Đặt jumper boot **JP7–JP11** về chế độ **JTAG**, cắm nguồn 12V và cáp Micro-USB vào cổng **PROG (J17)**, bật công tắc **POWER**.
2. Mở Vivado → **Open Hardware Manager → Auto Connect → Program Device** với file `vivado_proj/arm_single_cycle_zedboard.runs/impl_1/zedboard_top.bit`.
3. Đèn xanh dương **DONE** sáng báo hiệu nạp thành công. Nhấn nút **BTNC (`P16`)** để Reset.
4. Gạt công tắc **SW7..SW0** để quan sát kết quả trên **8 LED (`LD7..LD0`)**:

| Công tắc (`SW7..SW0`) | Nội dung hiển thị | Trạng thái 8 LED (`LD7..LD0`) | Giá trị |
| :--- | :--- | :---: | :---: |
| `0000_0000` | `DMEM[0]` | `0000_1111` | `0x0F` (15) |
| `0000_0001` | `DMEM[1]` | `1010_1111` | `0xAF` (175) |
| `0000_0010` | `DMEM[2]` | `0010_1100` | `0x2C` (44) |
| `0000_0011` | `DMEM[3]` | `1000_0011` | `0x83` (131) |
| `1000_0000` | `PC_out` | `0100_0100` | `0x44` |
| `1100_0000` | `WriteData` cuối cùng | `1000_0011` | `0x83` (131) |
