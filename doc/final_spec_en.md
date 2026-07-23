# async_fifo_32x64 Final Design Specification (English)

## 1. Design Objective

This design implements a **32-bit, 64-entry asynchronous FIFO** for transferring data between two independent clock domains.

Configuration:

| Parameter | Value | Description |
|---|---:|---|
| `DATA_WIDTH` | 32 | Data width. |
| `DEPTH` | 64 | FIFO storage depth. |
| `ADDR_WIDTH` | 6 | RAM address width, `log2(64)=6`. |
| `PTR_WIDTH` | 7 | Pointer width, one bit wider than address. |
| `AFULL_TH` | 4 | Almost-full threshold. |
| `AEMPTY_TH` | 4 | Almost-empty threshold. |

## 2. Interface

### Write Clock Domain

| Signal | Direction | Width | Description |
|---|---:|---:|---|
| `wr_clk` | input | 1 | Write clock. |
| `wr_rst_n` | input | 1 | Active-low write-domain reset. |
| `wr_en` | input | 1 | Write request. |
| `wr_data` | input | 32 | Write data. |
| `full` | output | 1 | FIFO full flag, generated in write domain. |
| `almost_full` | output | 1 | Almost-full flag, generated in write domain. |

### Read Clock Domain

| Signal | Direction | Width | Description |
|---|---:|---:|---|
| `rd_clk` | input | 1 | Read clock. |
| `rd_rst_n` | input | 1 | Active-low read-domain reset. |
| `rd_en` | input | 1 | Read request. |
| `rd_data` | output | 32 | Synchronous read data output. |
| `empty` | output | 1 | FIFO empty flag, generated in read domain. |
| `almost_empty` | output | 1 | Almost-empty flag, generated in read domain. |

## 3. Basic Operation

A write is accepted when:

```systemverilog
wr_en && !full
```

A read is accepted when:

```systemverilog
rd_en && !empty
```

Writes while full do not change FIFO contents. Reads while empty do not pop data.

## 4. Pointer Architecture

The FIFO uses the standard asynchronous FIFO architecture:

- Local binary pointers are used for RAM addressing and local occupancy calculation.
- Gray-coded pointers are used for cross-domain synchronization.
- Write pointer `wgray` is synchronized into the read domain by a 2FF synchronizer.
- Read pointer `rgray` is synchronized into the write domain by a 2FF synchronizer.

The pointer width is `ADDR_WIDTH + 1`. For a 64-entry FIFO:

```text
ADDR_WIDTH = 6
PTR_WIDTH  = 7
```

The lower 6 bits address the RAM. The extra MSB distinguishes wrap-around and allows full/empty disambiguation.

## 5. full / empty Detection

### empty

In the read domain, the FIFO is empty when the next read Gray pointer equals the synchronized write Gray pointer:

```systemverilog
empty_next = (rgray_next == rq2_wgray);
```

### full

In the write domain, the FIFO is full when the next write Gray pointer equals the synchronized read Gray pointer with the top two bits inverted:

```systemverilog
full_next = (wgray_next == {~wq2_rgray[PTR_WIDTH-1:PTR_WIDTH-2],
                             wq2_rgray[PTR_WIDTH-3:0]});
```

## 6. Almost Flags

### almost_full

Write-domain observed occupancy:

```text
used_w = wbin - rbin_sync_w
```

Default threshold:

```text
almost_full = 1 when used_w >= 60
```

This is equivalent to free entries less than or equal to 4.

### almost_empty

Read-domain observed occupancy:

```text
used_r = wbin_sync_r - rbin
```

Default threshold:

```text
almost_empty = 1 when used_r <= 4
```

## 7. CDC Note

Because the write and read domains are asynchronous, remote pointer synchronization has 2FF latency. Therefore:

- `full` deassertion may be conservatively delayed by several write clocks.
- `empty` deassertion may be conservatively delayed by several read clocks.
- This conservative latency is expected behavior, not a functional bug.

CDC safety is based on:

- Gray code changes only one bit at a time.
- Remote Gray pointers are synchronized by 2FF synchronizers.
- full/empty flags are generated in their local clock domains.

## 8. Current Limitations

- The delivered verification configuration is fixed to 32-bit × 64-entry.
- Parameter sweep verification is not included.
- Analog metastability behavior is not modeled in RTL simulation.
- No AXI/AHB ready-valid wrapper is provided.
