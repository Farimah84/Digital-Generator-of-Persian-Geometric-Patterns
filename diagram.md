``` mermaid

flowchart TB
    subgraph TOP["starShape - Structural"]
        CLK["clk"]
        RESET["reset"]
        ENABLE["enable"]
        PX["pixel_x"]
        PY["pixel_y"]
        CX["center_x"]
        CY["center_y"]

        subgraph GEO["u_geometry : star_geometry"]
            DX["Subtractor X<br/>dx = pixel_x - center_x"]
            DY["Subtractor Y<br/>dy = center_y - pixel_y"]
            RAD["Radius Calculation<br/>sqrt(dx² + dy²)"]
            ANG["Angle Calculation<br/>arctan(dy, dx)"]
            NORM["Angle Normalization<br/>TWO_PI"]
            POS["Position Calculation<br/>floor and sector"]
            BOUND["Boundary Radius<br/>INNER / OUTER"]
            CMP["Comparator<br/>radius <= boundary_radius"]
            INS["inside_star"]

            DX --> RAD
            DY --> RAD
            DX --> ANG
            DY --> ANG
            ANG --> NORM --> POS --> BOUND
            RAD --> CMP
            BOUND --> CMP
            CMP --> INS
        end

        subgraph COLOR["u_color : star_color"]
            AND["AND Gate<br/>enable AND inside_star"]
            CTRL["Clock / Reset Control"]
            REG["13-bit Output Registers"]
            SEL["Color Selection<br/>Golden / Background"]
            P["pattern_on"]
            RGB["rgb_out (11:0)"]

            AND --> SEL
            CTRL --> REG
            SEL --> REG
            REG --> P
            REG --> RGB
        end

        PX --> DX
        CX --> DX
        PY --> DY
        CY --> DY
        INS --> AND
        ENABLE --> AND
        CLK --> CTRL
        RESET --> CTRL
    end

```
