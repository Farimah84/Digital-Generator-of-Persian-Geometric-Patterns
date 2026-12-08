# Digital-Generator-of-Persian-Geometric-Patterns

## 12-Point Star Pattern Generator in VHDL

A modular VHDL design and simulation project that generates a 12-point star pattern using polar coordinate geometry and outputs a 12-bit RGB (4-4-4) color signal alongside a PGM grayscale testbench image (`star12.pgm`)[cite: 1].

---

## Overview

This project implements a structural hardware description of a 12-point star generator in **Active-HDL 13**[cite: 1]. The top-level module (`starShape`) separates geometric boundary detection from synchronous RGB output generation, verified through a self-checking pixel-scanning testbench (`starShape_TB`)[cite: 1].

---

## System Architecture

The design follows a **Structural Architecture** (`main.vhd`) divided into two primary sub-modules connected via an internal `inside_star_s` signal[cite: 1]:

![Top-Level Block Diagram](images/StarShape.jpg)

### 1. Top-Level Module (`starShape`)
- **Inputs:**
  - `clk` (`std_logic`): System clock (simulated with a `10 ns` period)[cite: 1].
  - `reset` (`std_logic`): Synchronous active-high reset[cite: 1].
  - `enable` (`std_logic`): Enables star pattern rendering[cite: 1].
  - `pixel_x`, `pixel_y`: Current pixel coordinates on the display plane[cite: 1].
  - `center_x`, `center_y`: Center coordinates of the star (default `320`, `240` in testbench)[cite: 1].
- **Outputs:**
  - `pattern_on` (`std_logic`): High (`'1'`) when the active pixel falls inside the star boundary[cite: 1].
  - `rgb_out` (`std_logic_vector(11 downto 0)`): 12-bit RGB (4-4-4) color output[cite: 1].

### 2. Geometry Module (`star_geometry` / `u_geometry`)
Evaluates whether a given `(pixel_x, pixel_y)` coordinate lies within the 12-point star[cite: 1].
- Converts Cartesian offsets (`dx`, `dy`) relative to `(center_x, center_y)` into polar coordinates (`radius`, `angle`) using `IEEE.MATH_REAL` (`sqrt`, `arctan`, `floor`)[cite: 1].
- Computes the radial boundary (`boundary_radius`) across angular sectors defined by `SECTOR_ANGLE` ($\pi / 6$), interpolating between `OUTER_RADIUS` and `INNER_RADIUS`[cite: 1].
- Drives `inside_star` high when `radius <= boundary_radius`[cite: 1].

![Star Geometry Block Diagram](images/StarGeometry.jpg)

### 3. Color & Output Module (`star_color` / `u_color`)
Synchronizes the geometry detection result to the rising edge of `clk` and drives the video output signals[cite: 1]:
- On `reset = '1'` or `enable = '0'`, deasserts `pattern_on` and outputs `BACKGROUND_COLOR`[cite: 1].
- When enabled and `inside_star = '1'`, asserts `pattern_on <= '1'` and drives `rgb_out` with `GOLDEN_COLOR`[cite: 1].

![Star Color Block Diagram](images/StarColor.jpg)

---

## Project Structure

```text
├── main.vhd             # Structural top-level (starShape) and sub-modules (star_geometry, star_color)
├── starshape_TB.vhd     # Testbench scanning a 201x201 pixel grid and exporting star12.pgm
├── starShape.bde        # Top-level block diagram schematic (Active-HDL)
├── star_geometry.bde    # Geometry module block diagram
├── star_color.bde       # Color output module block diagram
├── starShape12.awc      # Active-HDL waveform configuration
├── documentation.md     # Detailed Persian technical documentation
└── images/              # Block diagrams and simulation waveform captures
    ├── StarShape.jpg
    ├── StarGeometry.jpg
    ├── StarColor.jpg
    └── Waveform.jpg
```[cite: 1]

---

## Simulation & Verification

The testbench (`starShape_TB`) scans a $201 \times 201$ window ($x \in [220, 420]$, $y \in [140, 340]$) around the star center $(320, 240)$ over $40{,}401$ clock cycles ($\approx 404\ \mu\text{s}$ at `CLK_PERIOD = 10 ns`)[cite: 1].

### How to Run (Active-HDL 13)
1. Compile `main.vhd` first, followed by `starshape_TB.vhd`[cite: 1].
2. Set `starShape_TB` as the top-level simulation entity[cite: 1].
3. Run the simulation for **`500 us`**[cite: 1].
4. Upon completion, the console logs `Image generation completed: star12.pgm`, and a grayscale P2 PGM image (`star12.pgm`) is generated in the simulation working directory[cite: 1].

![Simulation Waveform](images/Waveform.jpg)

---

## Hardware Synthesis Notes

- **Simulation-Only Math:** `star_geometry` relies on floating-point `real` types and `MATH_REAL` functions (`sqrt`, `arctan`, `floor`), while `starshape_TB.vhd` uses `STD.TEXTIO` for file I/O[cite: 1].
- **FPGA Deployment:** To target physical FPGA hardware, replace floating-point trigonometric/square-root operations in `star_geometry` with fixed-point arithmetic, a **CORDIC** core, or precomputed **Look-Up Tables (LUTs)**[cite: 1].
