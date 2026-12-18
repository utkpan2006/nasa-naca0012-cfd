# Fluent setup summary: NACA 0012 validation

Case: NASA TMR "2D NACA 0012 Airfoil Validation" (https://tmbwg.github.io/turbmodels/naca0012_val.html)
Angles of attack: 0°, 10°, 15° | Tools: ANSYS Workbench Meshing, ANSYS Fluent (2D, double precision), MATLAB

## 1. Flow conditions

| Quantity | Value |
|---|---|
| Chord $c$ | 1 m |
| Mach number | 0.15 |
| Reynolds number (based on $c$) | $6 \times 10^6$ |
| Static temperature $T_\infty$ | 300 K |
| Velocity $U_\infty$ | about 52.08 m/s |
| Static pressure $p_\infty$ (absolute) | about 183,000 Pa (chosen so that $Re = 6 \times 10^6$ with Sutherland viscosity) |
| Density $\rho_\infty$ | about $2.127\text{ kg/m}^3$ |
| Viscosity $\mu$ | about $1.846 \times 10^{-5}\text{ Pa}\cdot\text{s}$ (Sutherland, 300 K) |
| Turbulence model | $k$-$\omega$ SST |
| Freestream turbulence | intensity 0.1 %, turbulent viscosity ratio 10 |

## 2. Geometry and domain

- NACA 0012 with sharp trailing edge, chord 1 m, leading edge at the origin.
- Far-field: semicircle of radius $12c$ upstream, rectangle extending $24c$ downstream, $12c$ above and below.
- The domain is split into 6 four-sided blocks (3 above and 3 below the $y = 0$ line) using split lines at the leading-edge region ($x \approx 0.1c$) and the trailing edge ($x = c$).
- Limitation: the far-field is much closer than the $500c$ used in the TMR reference grids.

## 3. Mesh (ANSYS Workbench Meshing)

- Structured C-H type mesh using Mapped Face Meshing on all 6 faces, Edge Sizing with Behavior = Hard.
- Size Function = Uniform, Capture Curvature = No, Defeature Size = $10^{-8}\text{ m}$.
- First cell height: about $2.5 \times 10^{-6}\text{ m}$ (wall-normal growth rate about 1.09).
- Cells: 165,000 (166,050 nodes)
- Quality: minimum orthogonal quality 0.39, maximum $y^+$ about 0.44 at $\alpha = 0^\circ$.
- Known issue: some scatter in $C_p$, $C_f$ and $y^+$ for $x/c < 0.1$, from cell skewness in the nose block.

Edge sizing used (divisions / bias):

| Edge group | Divisions | Bias |
|---|---|---|
| Nose edges (LE to $x = 0.1c$) | 100 | 4 |
| Outer arcs | 100 | 30 |
| Mid-chord surfaces and matching top/bottom segments | 200 | 6 (small at both ends) |
| Wall-normal lines | 150 | about $4 \times 10^5$ (small at the airfoil) |
| Outlet edges | 150 | 2,000 |
| Wake line and matching top/bottom segments | 200 | 300 |

Named selections: `inlet` (arc), `top`, `bottom`, `outlet`, `airfoil`.

## 4. Fluent setup

| Item | Setting |
|---|---|
| Solver | Pressure-based, steady, 2D planar, energy equation on |
| Viscous model | $k$-$\omega$ SST |
| Material | Air, ideal gas, Sutherland viscosity (3 coefficients) |
| Operating pressure | 0 Pa (all pressures absolute) |
| Far-field zones | `inlet`, `top`, `bottom`, `outlet`: `pressure-far-field` |
| Far-field values | Gauge pressure 183,000 Pa, Mach 0.15, $T = 300\text{ K}$, turbulence intensity 0.1 %, viscosity ratio 10 |
| Wall | `airfoil`: stationary, no slip, smooth |
| Reference values | Area $1\text{ m}^2$, length 1 m, depth 1 m, density about $2.127\text{ kg/m}^3$, velocity about 52.08 m/s, pressure 183,000 Pa, $T = 300\text{ K}$ |

Angle of attack is set through the flow direction on all four far-field zones (the airfoil is not rotated, so one mesh is used for every angle):

| $\alpha$ | $\cos \alpha$ (X) | $\sin \alpha$ (Y) | $C_d$ vector | $C_l$ vector |
|---|---|---|---|---|
| $0^\circ$ | 1 | 0 | (1, 0) | (0, 1) |
| $10^\circ$ | 0.984808 | 0.173648 | (0.984808, 0.173648) | (-0.173648, 0.984808) |
| $15^\circ$ | 0.965926 | 0.258819 | (0.965926, 0.258819) | (-0.258819, 0.965926) |

## 5. Solution method

- Pressure-velocity coupling: Coupled with Pseudo Transient (Local Time Step); SIMPLE was used where Coupled diverged at the start.
- Spatial discretization: Pressure second order; density, momentum, $k$, $\omega$ and energy second order upwind; gradient least squares cell based.
- Flow Courant number: 5 (Coupled solver with Pseudo Transient local time stepping).
- Initialization: standard, from the far-field values; the $10^\circ$ case started from the converged $0^\circ$ solution, and $15^\circ$ from $10^\circ$.
- Convergence checked by: residuals, steady $C_l$ and $C_d$, and net mass flow through the far-field boundaries ($\alpha = 0^\circ$: about $-4 \times 10^{-4}\text{ kg/s}$).

## 6. Post-processing

- $C_p$, $C_f$ and $y^+$ exported from Fluent XY Plots on the `airfoil` wall (Node Values off).
- $C_l$ and $C_d$ from force report definitions on the `airfoil` wall.
- Plots and comparison with Gregory & O'Reilly $C_p$ data made with the MATLAB scripts in each `aoa_XX` folder.

## 7. Results summary

| $\alpha$ | $C_l$ | $C_d$ | Max $y^+$ |
|---|---|---|---|
| $0^\circ$ | -0.000631 | 0.008365 | about 0.44 |
| $10^\circ$ | 1.0019333 | 0.01556348 | 1.20301 |
| $15^\circ$ | 1.3256041 | 0.031998354 | 1.44548 |

Values are also stored in `results/cd_and_cl.xlsx`.

## 8. References

- NASA Turbulence Modeling Resource, 2D NACA 0012 Airfoil Validation Case: https://tmbwg.github.io/turbmodels/naca0012_val.html
- Gregory, N. and O'Reilly, C. L., low-speed aerodynamic characteristics of NACA 0012 aerofoil section (pressure data, $Re = 3 \times 10^6$), as provided on the TMR page.
- Ladson, C. L., effects of independent variation of Mach and Reynolds numbers on the low-speed aerodynamic characteristics of the NACA 0012 airfoil, NASA TM 4074 (force data), as provided on the TMR page.