در ادامه، یک فایل `README.md` کامل و استاندارد به زبان انگلیسی برای این پروژه (مبتنی بر کدهای `main.vhd` و `starshape_TB.vhd` و ساختار ماژولار نسخه ۲) آماده شده است:

```markdown
# Digital Generator of Persian Geometric Patterns (12-Pointed Star in VHDL)

A structural VHDL design and simulation testbench that generates a 12-pointed Persian geometric star pattern by evaluating pixel coordinates in polar space and outputting a 12-bit RGB color value alongside a grayscale PGM image (`star12.pgm`)[cite: 1, 7, 8].

---

## Overview

Inspired by traditional Timurid and Persian geometric tilework, this project determines whether a given screen pixel `(pixel_x, pixel_y)` lies inside or outside a 12-pointed star centered at `(center_x, center_y)`[cite: 7, 8].

The current version (**v2**) uses a **Structural** top-level architecture (`starShape`) that separates geometric evaluation from synchronous color output generation via component instantiation and `port map` connections[cite: 7, 8, 9].

### Key Specifications

| Parameter | Value | Description |
| :--- | :--- | :--- |
| **Workspace** | `twelve_pointed_star` | Active-HDL workspace name[cite: 7, 8] |
| **Top-Level Entity** | `starShape` | Structural architecture connecting `star_geometry` and `star_color`[cite: 7, 8] |
| **Testbench Entity** | `starShape_TB` | Generates clock/reset stimuli and writes `star12.pgm`[cite: 6, 8] |
| **Clock Period** | `10 ns` (100 MHz) | Synchronous output sampling clock[cite: 6, 8] |
| **Star Center** | `(320, 240)` | Default center coordinates[cite: 6, 8] |
| **Outer / Inner Radius** | `100.0` / `55.0` px | Tip radius and valley radius of the 12-pointed star[cite: 7, 8] |
| **Scan Region** | `x ∈ [220, 420]`, `y ∈ [140, 340]` | `201 × 201` pixel bounding box (`40,401` pixels total)[cite: 6, 8] |
| **Simulation Duration** | `500 us` | Covers the ~`404 us` required to scan all `40,401` pixels[cite: 8] |
| **Output Colors** | Gold (`0xFA0`) / Navy (`0x113`) | 12-bit RGB (`4-4-4` format)[cite: 7, 8] |

---

## System Architecture

The top-level module `starShape` in `main.vhd` connects two sub-modules using an internal signal `inside_star_s`[cite: 7, 9]:

```text
  pixel_x, pixel_y  ──┐
  center_x, center_y ─┼──► [ u_geometry : star_geometry ] ──( inside_star_s )──┐
                      │                                                        │
  clk, reset, enable ─┼────────────────────────────────────────────────────────┼──► [ u_color : star_color ] ──► pattern_on, rgb_out(11:0)

```

### 1. `star_geometry` (Combinational Logic)

* **Inputs:** `pixel_x`, `pixel_y`, `center_x`, `center_y` (`integer range 0 to 1023`)


* **Output:** `inside_star` (`std_logic`)


* **Operation:**
1. Computes relative coordinates `dx = pixel_x - center_x` and `dy = center_y - pixel_y` (inverting the vertical axis from screen space to Cartesian space).


2. Converts `(dx, dy)` to polar coordinates (`radius` via `sqrt` and `angle` via `arctan(dy, dx)` normalized to `[0, 2π)`).


3. Maps the angle into a symmetric `30°` (`π/6` rad) sector (`position ∈ [0.0, 0.5]`).


4. Linearly interpolates `boundary_radius` between `OUTER_RADIUS` (`100.0` at tips) and `INNER_RADIUS` (`55.0` at valleys), asserting `inside_star <= '1'` when `radius <= boundary_radius`.





### 2. `star_color` (Sequential Logic)

* **Inputs:** `clk`, `reset`, `enable`, `inside_star` (`std_logic`)


* **Outputs:** `pattern_on` (`std_logic`), `rgb_out` (`std_logic_vector(11 downto 0)`)


* **Operation:**
* **Asynchronous Reset (`reset = '1'`):** Clears `pattern_on <= '0'` and `rgb_out <= (others => '0')`.


* **Rising Clock Edge (`rising_edge(clk)`):** When `enable = '1'` and `inside_star = '1'`, sets `pattern_on <= '1'` and `rgb_out <= "111110100000"` (Golden); otherwise sets `pattern_on <= '0'` and `rgb_out <= "000100010011"` (Dark Navy Background).





---

## Repository Structure

```text
Digital-Generator-of-Persian-Geometric-Patterns-main/
├── main.vhd                  # VHDL source: star_geometry, star_color, and starShape (Structural)
├── starshape_TB.vhd          # VHDL testbench generating star12.pgm
├── twelve_pointed_star.aws   # Active-HDL workspace file
├── documentation.md          # Detailed Persian project documentation
├── README.md                 # Project overview (this file)
├── LICENSE                   # Project license
└── images/                   # Reference patterns, block diagrams, waveforms, and rendered output
    ├── StarShape.jpg
    ├── StarGeometry.jpg
    ├── StarColor.jpg
    ├── Waveform.jpg
    ├── star12.png
    ├── sample1.jpg
    ├── sample2.png
    └── sample3.png

```

---

## How to Run Simulation (Active-HDL)

1. **Open the Workspace:** Launch **Aldec Active-HDL** and open `twelve_pointed_star.aws`.


2. **Compile Source Files in Order:**
* First compile `main.vhd` (so `star_geometry` and `star_color` are compiled before `starShape`).


* Next compile `starshape_TB.vhd`.




3. **Set Top-Level & Initialize Simulation:**
* Select `starShape_TB` as the top-level simulation entity.


* Initialize the simulation and add signals (`clk`, `reset`, `enable`, `pixel_x`, `pixel_y`, `center_x`, `center_y`, `inside_star_s`, `pattern_on`, `rgb_out`) to the Waveform viewer.




4. **Run Simulation:**
* Run the simulation for **`500 us`**.


* Once complete, the console will log: `Image generation completed: star12.pgm`.




5. **View Output Image:**
* Locate `star12.pgm` (ASCII `P2` grayscale format, `201 × 201`) in your simulation working directory and open it with any PGM-compatible image viewer (such as GIMP, IrfanView, or ImageMagick).





---

## Design Notes & Synthesis Limitations

* **Simulation-Only Model:** `star_geometry` relies on `IEEE.MATH_REAL` (`real`, `sqrt`, `arctan`, `floor`), and `starshape_TB.vhd` uses `STD.TEXTIO` for file I/O. Consequently, this design is intended for behavioral/structural simulation and is **not directly synthesizable** onto an FPGA.


* **Path to FPGA Hardware Synthesis:** To target an FPGA (using LUTs and Flip-Flops), replace floating-point trigonometric operations with fixed-point arithmetic, a **CORDIC** core for angle computation, or a precomputed **Look-Up Table (LUT)** storing squared boundary radii.



---

## License

This project is distributed under the terms specified in the [Apache License]([https://www.google.com/search?q=LICENSE](https://www.apache.org/licenses/LICENSE-2.0.txt)) file.
