# async_fifo_32x64 最终设计规格说明（中文）

## 1. 设计目标

本设计实现一个 **32-bit 数据宽度、64-entry 深度的异步 FIFO**，用于在两个相互独立的时钟域之间传递数据。

参数配置：

| 参数 | 值 | 说明 |
|---|---:|---|
| `DATA_WIDTH` | 32 | 数据位宽。 |
| `DEPTH` | 64 | FIFO 存储深度。 |
| `ADDR_WIDTH` | 6 | RAM 地址宽度，`log2(64)=6`。 |
| `PTR_WIDTH` | 7 | 指针宽度，比地址多 1 bit，用于区分空/满。 |
| `AFULL_TH` | 4 | almost full 阈值。 |
| `AEMPTY_TH` | 4 | almost empty 阈值。 |

## 2. 接口定义

### 写时钟域

| 信号 | 方向 | 位宽 | 说明 |
|---|---:|---:|---|
| `wr_clk` | input | 1 | 写时钟。 |
| `wr_rst_n` | input | 1 | 写域低有效复位。 |
| `wr_en` | input | 1 | 写请求。 |
| `wr_data` | input | 32 | 写数据。 |
| `full` | output | 1 | FIFO 满标志，在写域产生。 |
| `almost_full` | output | 1 | 接近满标志，在写域产生。 |

### 读时钟域

| 信号 | 方向 | 位宽 | 说明 |
|---|---:|---:|---|
| `rd_clk` | input | 1 | 读时钟。 |
| `rd_rst_n` | input | 1 | 读域低有效复位。 |
| `rd_en` | input | 1 | 读请求。 |
| `rd_data` | output | 32 | 读数据，同步输出。 |
| `empty` | output | 1 | FIFO 空标志，在读域产生。 |
| `almost_empty` | output | 1 | 接近空标志，在读域产生。 |

## 3. 基本操作

写接受条件：

```systemverilog
wr_en && !full
```

读接受条件：

```systemverilog
rd_en && !empty
```

当 FIFO 满时，继续写不会改变 FIFO 内容；当 FIFO 空时，继续读不会弹出数据。

## 4. 指针结构

本设计使用经典异步 FIFO 结构：

- 本地 binary pointer 用于 RAM 地址和本地 occupancy 计算。
- Gray pointer 用于跨时钟域同步。
- 写指针 `wgray` 通过 2FF 同步到读域。
- 读指针 `rgray` 通过 2FF 同步到写域。

指针宽度为 `ADDR_WIDTH + 1`，对于 64 深度 FIFO：

```text
ADDR_WIDTH = 6
PTR_WIDTH  = 7
```

低 6 位用于 RAM 地址，高 1 位用于区分指针是否绕回，从而区分 full 与 empty。

## 5. full / empty 判定

### empty

在读域中，当下一拍读 Gray 指针等于同步后的写 Gray 指针时，FIFO 为空：

```systemverilog
empty_next = (rgray_next == rq2_wgray);
```

### full

在写域中，当下一拍写 Gray 指针等于同步后的读 Gray 指针并且高两位取反、低位相等时，FIFO 为满：

```systemverilog
full_next = (wgray_next == {~wq2_rgray[PTR_WIDTH-1:PTR_WIDTH-2],
                             wq2_rgray[PTR_WIDTH-3:0]});
```

## 6. almost flags

### almost_full

写域观察到的使用量：

```text
used_w = wbin - rbin_sync_w
```

默认阈值：

```text
almost_full = 1 when used_w >= 60
```

等价于剩余空位小于等于 4。

### almost_empty

读域观察到的使用量：

```text
used_r = wbin_sync_r - rbin
```

默认阈值：

```text
almost_empty = 1 when used_r <= 4
```

## 7. CDC 说明

由于写域和读域异步，远端指针同步存在 2FF 延迟。因此：

- `full` 释放可能比真实可写时刻保守地晚几个写时钟。
- `empty` 释放可能比真实可读时刻保守地晚几个读时钟。
- 这种延迟是异步 FIFO 的正常行为，不是功能错误。

CDC 安全性来自：

- Gray code 每次只变化 1 bit。
- 远端 Gray pointer 使用 2FF synchronizer。
- full/empty 在各自本地时钟域产生。

## 8. 当前限制

- 当前交付固定验证 32-bit × 64-entry 配置。
- 不做参数 sweep。
- 不模拟模拟层面 metastability。
- 不提供 AXI/AHB ready-valid 包装层。
