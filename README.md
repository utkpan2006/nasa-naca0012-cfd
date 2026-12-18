<div align="center">

# NACA 0012 Airfoil CFD Validation

**2D RANS validation of the NASA Turbulence Modeling Resource NACA 0012 case using ANSYS Fluent and the $k$-$\omega$ SST model**

![Solver](https://img.shields.io/badge/Solver-ANSYS%20Fluent-ffb71b?style=flat-square)
![Meshing](https://img.shields.io/badge/Meshing-ANSYS%20Workbench-blue?style=flat-square)
![Turbulence](https://img.shields.io/badge/Turbulence-k--ω%20SST-informational?style=flat-square)
![Post-processing](https://img.shields.io/badge/Post--processing-MATLAB-orange?style=flat-square)
![Re](https://img.shields.io/badge/Re-6×10⁶-lightgrey?style=flat-square)
![Mach](https://img.shields.io/badge/Mach-0.15-lightgrey?style=flat-square)

</div>

---

## Overview

This repository documents a validation study of the **NACA 0012 airfoil** at three angles of attack ($0^\circ$, $10^\circ$, $15^\circ$), following the NASA Turbulence Modeling Resource (TMR) case
[2D NACA 0012 Airfoil Validation](https://tmbwg.github.io/turbmodels/naca0012_val.html).

A structured C-H type mesh (165,000 cells, $y^+ < 1.5$) was built in ANSYS Workbench Meshing and solved in ANSYS Fluent (2D, double precision) with the $k$-$\omega$ SST turbulence model. Surface pressure coefficient $C_p$, skin friction coefficient $C_f$, $y^+$, and the integrated lift and drag coefficients $C_l$, $C_d$ were extracted and compared against the experimental data provided on the TMR page.

## Results at a glance

| $\alpha$ | $C_l$ | $C_d$ | Max $y^+$ |
|:---:|:---:|:---:|:---:|
| $0^\circ$  | -0.000631 | 0.008365 | ≈ 0.44 |
| $10^\circ$ | 1.001933  | 0.015563 | 1.203 |
| $15^\circ$ | 1.325604  | 0.031998 | 1.445 |

The full table is stored in [`results/cd_and_cl.xlsx`](results/cd_and_cl.xlsx).

### Summary plots

<p align="center">
  <img src="results/summary_aoa_00.png" width="32%" alt="Summary at 0 degrees">
  <img src="results/summary_aoa_10.png" width="32%" alt="Summary at 10 degrees">
  <img src="results/summary_aoa_15.png" width="32%" alt="Summary at 15 degrees">
</p>
<p align="center"><em>Summary at α = 0°, 10°, 15° (left to right)</em></p>

---

## Flow conditions

| Quantity | Value |
|---|---|
| Chord, $c$ | 1 m |
| Mach number | 0.15 |
| Reynolds number (based on $c$) | $6 \times 10^6$ |
| Static temperature, $T_\infty$ | 300 K |
| Velocity, $U_\infty$ | ≈ 52.08 m/s |
| Static pressure, $p_\infty$ (absolute) | ≈ 183,000 Pa |
| Density, $\rho_\infty$ | ≈ 2.127 kg/m³ |
| Dynamic viscosity, $\mu$ | ≈ $1.846 \times 10^{-5}$ Pa·s (Sutherland, 300 K) |
| Turbulence model | $k$-$\omega$ SST |
| Freestream turbulence | Intensity 0.1 %, turbulent viscosity ratio 10 |

> $p_\infty$ was chosen so that $Re = 6 \times 10^6$ is recovered with Sutherland viscosity at $M = 0.15$ and $T = 300$ K.

## Geometry and computational domain

- NACA 0012 with a **sharp trailing edge**, chord 1 m, leading edge at the origin.
- Far-field: semicircle of radius $12c$ upstream, rectangle extending $24c$ downstream and $12c$ above and below.
- The domain is split into **6 four-sided blocks** (3 above, 3 below $y = 0$) using split lines at the leading-edge region ($x \approx 0.1c$) and at the trailing edge ($x = c$).

> **Limitation:** the far-field is much closer than the $500c$ used in the TMR reference grids.

## Mesh

<p align="center">
  <img src="mesh/final_mesh.png" width="48%" alt="Full computational mesh">
  <img src="mesh/mesh_closeup.png" width="48%" alt="Mesh close-up near the airfoil">
</p>
<p align="center"><em>Full computational mesh (left) and close-up near the airfoil (right)</em></p>

| Property | Value |
|---|---|
| Topology | Structured C-H type, Mapped Face Meshing on all 6 faces |
| Cells / nodes | 165,000 / 166,050 |
| First cell height | ≈ $2.5 \times 10^{-6}$ m |
| Wall-normal growth rate | ≈ 1.09 |
| Minimum orthogonal quality | 0.39 |
| Maximum $y^+$ ($\alpha = 0^\circ$) | ≈ 0.44 |
| Sizing settings | Edge Sizing (Behavior = Hard), Size Function = Uniform, Capture Curvature = No, Defeature Size = $10^{-8}$ m |

<details>
<summary><b>Edge sizing used</b></summary>

| Edge group | Divisions | Bias |
|---|:---:|:---:|
| Nose edges (LE to $x = 0.1c$) | 100 | 4 |
| Outer arcs | 100 | 30 |
| Mid-chord surfaces and matching top/bottom segments | 200 | 6 (small at both ends) |
| Wall-normal lines | 150 | ≈ $4 \times 10^5$ (small at the airfoil) |
| Outlet edges | 150 | 2,000 |
| Wake line and matching top/bottom segments | 200 | 300 |

Named selections: `inlet` (arc), `top`, `bottom`, `outlet`, `airfoil`.

</details>

> **Known issue:** some scatter in $C_p$, $C_f$ and $y^+$ appears for $x/c < 0.1$, caused by cell skewness in the nose block.

---

## Solver setup (ANSYS Fluent)

| Item | Setting |
|---|---|
| Solver | Pressure-based, steady, 2D planar, energy equation on, double precision |
| Viscous model | $k$-$\omega$ SST |
| Material | Air, ideal gas, Sutherland viscosity (3 coefficients) |
| Operating pressure | 0 Pa (all pressures absolute) |
| Far-field zones | `inlet`, `top`, `bottom`, `outlet`: `pressure-far-field` |
| Far-field values | Gauge pressure 183,000 Pa, Mach 0.15, $T = 300$ K, turbulence intensity 0.1 %, viscosity ratio 10 |
| Wall | `airfoil`: stationary, no slip, smooth |
| Reference values | Area 1 m², length 1 m, depth 1 m, $\rho \approx 2.127$ kg/m³, $U \approx 52.08$ m/s, $p = 183{,}000$ Pa, $T = 300$ K |

### Setting the angle of attack

The airfoil is **not rotated**: the angle of attack is applied through the flow direction on all four far-field zones, so a single mesh serves every case. The drag and lift force vectors are rotated accordingly.

| $\alpha$ | $\cos\alpha$ (X) | $\sin\alpha$ (Y) | $C_d$ vector | $C_l$ vector |
|:---:|:---:|:---:|:---:|:---:|
| $0^\circ$  | 1        | 0        | (1, 0)                 | (0, 1)                  |
| $10^\circ$ | 0.984808 | 0.173648 | (0.984808, 0.173648)   | (-0.173648, 0.984808)   |
| $15^\circ$ | 0.965926 | 0.258819 | (0.965926, 0.258819)   | (-0.258819, 0.965926)   |

### Solution method

- **Pressure-velocity coupling:** Coupled with Pseudo Transient (local time step). SIMPLE was used where Coupled diverged at the start.
- **Discretization:** pressure second order; density, momentum, $k$, $\omega$ and energy second order upwind; gradient least squares cell based.
- **Flow Courant number:** 5.
- **Initialization:** standard, from far-field values. The $10^\circ$ case started from the converged $0^\circ$ solution, and $15^\circ$ from $10^\circ$.
- **Convergence monitors:** residuals, steady $C_l$ and $C_d$, and net mass flow through the far-field boundaries (≈ $-4 \times 10^{-4}$ kg/s at $\alpha = 0^\circ$).

---

## Validation against experiment

Post-processing is done with the MATLAB script in each `aoa_XX/` folder, which reads the Fluent XY-plot exports and overlays the experimental $C_p$ data.

- $C_p$, $C_f$ and $y^+$ are exported from Fluent XY Plots on the `airfoil` wall (Node Values off).
- $C_l$ and $C_d$ come from force report definitions on the `airfoil` wall.
- Pressure data: Gregory and O'Reilly ($Re = 3 \times 10^6$), as provided on the TMR page.
- Force data: Ladson, NASA TM 4074, as provided on the TMR page.

> **Note:** the Gregory and O'Reilly pressure data were measured at $Re = 3 \times 10^6$, while the simulations run at $Re = 6 \times 10^6$. Small differences in $C_p$ are therefore expected in addition to modelling and far-field effects.

### α = 0°

<p align="center">
  <img src="aoa_00/figures/fig_cp_a0.png" width="75%" alt="Surface pressure coefficient at 0 degrees">
</p>
<p align="center"><em>Surface pressure coefficient, CFD vs Gregory and O'Reilly</em></p>

<p align="center">
  <img src="aoa_00/figures/fig_cf_a0.png" width="48%" alt="Skin friction coefficient at 0 degrees">
  <img src="aoa_00/figures/fig_yplus_a0.png" width="48%" alt="Wall y+ at 0 degrees">
</p>
<p align="center"><em>Skin friction coefficient (left) and wall y<sup>+</sup> (right)</em></p>

### α = 10°

<p align="center">
  <img src="aoa_10/figures/fig_cp_a10.png" width="95%" alt="Surface pressure coefficient at 10 degrees with leading-edge zoom">
</p>
<p align="center"><em>Surface pressure coefficient with leading-edge zoom, CFD vs Gregory and O'Reilly</em></p>

<p align="center">
  <img src="aoa_10/figures/fig_cf_a10.png" width="48%" alt="Skin friction coefficient at 10 degrees">
  <img src="aoa_10/figures/fig_yplus_a10.png" width="48%" alt="Wall y+ at 10 degrees">
</p>
<p align="center"><em>Skin friction coefficient (left) and wall y<sup>+</sup> (right)</em></p>

### α = 15°

<p align="center">
  <img src="aoa_15/figures/fig_cp_a15.png" width="95%" alt="Surface pressure coefficient at 15 degrees with leading-edge zoom">
</p>
<p align="center"><em>Surface pressure coefficient with leading-edge zoom, CFD vs Gregory and O'Reilly</em></p>

<p align="center">
  <img src="aoa_15/figures/fig_cf_a15.png" width="48%" alt="Skin friction coefficient at 15 degrees">
  <img src="aoa_15/figures/fig_yplus_a15.png" width="48%" alt="Wall y+ at 15 degrees">
</p>
<p align="center"><em>Skin friction coefficient (left) and wall y<sup>+</sup> (right)</em></p>

---

## Repository structure

```
nasa-naca0012-cfd/
├── README.md
├── .gitignore
├── setup/
│   └── fluent_setup_summary.md      # BCs, solver settings, mesh parameters
├── mesh/
│   ├── final_mesh.png
│   └── mesh_closeup.png
├── reference/
│   └── CP_Gregory_expdata.dat       # experimental Cp, source: NASA TMR
├── results/
│   ├── cd_and_cl.xlsx
│   ├── summary_aoa_00.png
│   ├── summary_aoa_10.png
│   └── summary_aoa_15.png
├── aoa_00/
│   ├── cp_a0.xy
│   ├── cf_a0.xy
│   ├── wall_yplus_a0.xy
│   ├── plot_validation_a0.m
│   └── figures/
│       ├── fig_cp_a0.png
│       ├── fig_cf_a0.png
│       └── fig_yplus_a0.png
├── aoa_10/                          # same layout, a10 file names
└── aoa_15/                          # same layout, a15 file names
```

## How to reproduce

1. Build the geometry and mesh in ANSYS Workbench using the parameters in [`setup/fluent_setup_summary.md`](setup/fluent_setup_summary.md).
2. Open Fluent (2D, double precision) and apply the solver and boundary-condition settings above.
3. Set the flow direction and the $C_d$ / $C_l$ vectors for the chosen $\alpha$.
4. Run the $0^\circ$ case first, then restart $10^\circ$ from $0^\circ$ and $15^\circ$ from $10^\circ$.
5. Export $C_p$, $C_f$ and $y^+$ as XY plots into the matching `aoa_XX/` folder.
6. Run `plot_validation_aXX.m` in MATLAB to regenerate the figures.

## Limitations and next steps

- Far-field is at $12c$ to $24c$, not the $500c$ used in the TMR grids, which can influence the lift at higher angles of attack.
- Cell skewness in the nose block causes scatter for $x/c < 0.1$.
- Only one mesh was used; a grid convergence study on the TMR family of grids would quantify discretization error.
- At $15^\circ$ the flow is close to stall, so results there are the most sensitive to the turbulence model and mesh.

## References

1. NASA Turbulence Modeling Resource, [2D NACA 0012 Airfoil Validation Case](https://tmbwg.github.io/turbmodels/naca0012_val.html).
2. Gregory, N. and O'Reilly, C. L., low-speed aerodynamic characteristics of NACA 0012 aerofoil section (pressure data, $Re = 3 \times 10^6$), as provided on the TMR page.
3. Ladson, C. L., effects of independent variation of Mach and Reynolds numbers on the low-speed aerodynamic characteristics of the NACA 0012 airfoil, NASA TM 4074 (force data), as provided on the TMR page.

## Author

**Utkarsh Pandey**
