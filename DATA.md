# Simulations and data

## The simulations

Both configurations use UCLA-ROMS.

- **Idealized ridge.** A periodic channel 2000 km across a ridge and 1000 km along it, with 4-km grid spacing and 160 levels. The equation of state is linear in temperature: b = g α_T (θ − 1 °C), with α_T = 2 × 10⁻⁴ °C⁻¹.
  - The 3D run is eddying and wind forced.
  - The 2D run is two grid cells (8 km) along the ridge. It has no wind, and it prescribes the time-mean and along-ridge-mean vertical diffusivity and viscosity of the 3D run.
  - Fields are means over model years 16–20, which have 366 days each; output is daily.
  - Unless noted, ridge fields are averaged along the ridge and over its two flanks. In that average the across-ridge direction is mirrored, so x is the distance from the ridge crest.
- **Pacific.** A 6-km simulation of most of the Pacific with 100 levels. Its configuration follows Damien et al. (2026). Its version of UCLA-ROMS also saves the time-mean volume transports through the cell faces, from which the horizontal eddy fluxes of Figure 4e are computed.
  - Mean fields are the 2019–2021 mean of monthly averages.
  - The snapshot in Figure 3a, from 1 January 2021 00:00 UTC, comes from an earlier run of the same configuration with an older version of UCLA-ROMS; the run that gives the mean fields saved no snapshots.

BBL is the bottom boundary layer and SBL the surface boundary layer, both diagnosed by the KPP scheme unless noted. HAB is the height above bottom.

## Files

Load a file with `S = load('data/Figure2_Ridge.mat')`. Each file also holds a short `info` text. Units are SI unless noted; x is in km.

### `data/Figure2_Ridge.mat`

**`overview`** — Figure 2a, the 3D run.

| Variable | Size | Units | Description |
| --- | --- | --- | --- |
| `xKm`, `yKm` | 500, 250 | km | Cell centres: across the ridge from the crest (−998 to 998), and along the ridge (2 to 998) |
| `xEdgesKm`, `yEdgesKm` | 501, 251 | km | Cell edges, where `vorticity` is given |
| `bottomDepth` | 500 × 250 | m | Model bathymetry h |
| `progradeVelocity` | 500 × 250 | m s⁻¹ | Time-mean prograde velocity averaged over the BBL. The velocity is averaged from the seafloor to the time-mean BBL thickness, then projected onto sgn(f) (∇h × ẑ)/\|∇h\|. It is positive with shallower water to the right of the flow in the Northern Hemisphere. |
| `vorticity` | 501 × 251 | s⁻¹ | Instantaneous relative vorticity times sgn(f) of the velocity averaged over the SBL, on 14 July 2019 00:00 (`vorticityTime`) |
| `isothermFaces`, `isothermVertices` | 262510 × 3, 132030 × 3 | –, [km km m] | The time-mean 1.5 °C isotherm as a triangulated surface. Vertices are x, y and z, with z negative downward. |
| `isothermTemperature` | 1 | °C | The temperature of that isotherm, 1.5 |

**`overturning`** — Figure 2b–e.

| Variable | Size | Units | Description |
| --- | --- | --- | --- |
| `xKm` | 150 | km | Distance from the ridge crest, at the across-ridge velocity points (4 to 600) |
| `heightAboveBottom` | 151 | m | 0, 2, …, 300 |
| `psi2DMean`, `psi3DMean` | 150 × 151 | m² s⁻¹ | Eulerian-mean overturning streamfunction Ψ_mean of the 2D and 3D runs (definition below) |
| `psi3DResidual` | 150 × 151 | m² s⁻¹ | Residual overturning streamfunction Ψ_res of the 3D run (definition below) |
| `psi3DEddy` | 150 × 151 | m² s⁻¹ | Ψ_eddy = Ψ_res − Ψ_mean, at equal HAB |

- **Ψ_mean** is the time-mean across-slope velocity integrated upward from the seafloor to each HAB.
- **Ψ_res** is the time-mean transport of water colder than a given potential temperature, placed at the time-mean HAB of that isotherm. It is computed in temperature classes 0.001 °C wide below 1.3 °C and 0.1 °C wide above, from the 1830 daily snapshots of years 16–20.
- **Transports** are per unit along-ridge length: the along-ridge integral divided by the run's along-ridge extent (1000 km in 3D, 8 km in 2D).
- **Sign:** positive is net transport away from the crest (downslope) below that height.
- **Gaps:** NaN marks levels where the temperature classes give no height.

**`section3D`, `section2D`** — Figure 2f, g. These hold the BBL lines of panels (b)–(e) too.

| Variable | Size | Units | Description |
| --- | --- | --- | --- |
| `xKm` | 151 | km | Distance from the ridge crest, 0 to 602. The first column, 2 km from the crest, is placed on the crest. |
| `z` | 151 × 160 | m | Depth of the model levels (negative), from the time-mean free surface |
| `heightAboveBottom` | 151 × 160 | m | Height of the model levels above the seafloor |
| `mixingTendency` | 151 × 160 | m s⁻³ | Time-mean buoyancy tendency from vertical mixing: g α_T times the temperature tendency of the model's mixing scheme, from its online diagnostics |
| `temperature` | 151 × 160 | °C | Time-mean potential temperature |
| `zBed` | 151 | m | Seafloor depth (negative) |
| `bblHeight` | 151 | m | Time-mean top of the BBL (definition below) |

- **3D run:** `bblHeight` is the time-mean KPP BBL thickness.
- **2D run:** the 2D run has no KPP, so `bblHeight` is the lowest height where the time-mean temperature exceeds its value at the bottom level by 0.001 °C.

### `data/Figure3_Pacific.mat`

| Variable | Size | Units | Description |
| --- | --- | --- | --- |
| `domain.lon`, `domain.lat` | 3682 × 1922 | °E, °N | Longitude and latitude of the grid points |
| `domain.depth` | 3682 × 1922 | m | Model bathymetry h |
| `domain.mask` | 3682 × 1922 | – | True over the ocean |
| `domain.cellArea` | 3682 × 1922 | m² | Grid-cell area |
| `domain.spacingKm` | 1 | km | Mean grid spacing. The figure draws grid index times this spacing, which is the model's rotated conformal projection. |
| `surfaceVorticity` | 3681 × 1921 | s⁻¹ | Instantaneous relative vorticity times sgn(f) of the velocity averaged over the SBL, on 1 January 2021 00:00 UTC (`surfaceVorticityTime`), at the cell corners |
| `bblProgradeVelocity` | 3682 × 1922 | m s⁻¹ | 2019–2021 mean prograde velocity averaged over the BBL, defined as for the ridge. It is NaN over land, flat seafloor, and where the BBL is undefined. |
| `budgetPacific` | 40 per term | m s⁻³ | Near-bottom buoyancy budget of Figure 3d (described below) |
| `budgetRidge` | 40 per term | m s⁻³ | The same budget for the ridge's 3D run, Figure 3e (described below) |

- **Panel (c)** is computed by `Plot_Figure3.m` from `bblProgradeVelocity`, `domain.depth`, `domain.mask` and `domain.cellArea`. It covers the seafloor deeper than 2000 m.
- **`budgetPacific` fields:** `heightNormalized` holds the layer centres in HAB divided by the column's time-mean BBL thickness (0.05 to 3.95). `mixing`, `meanAdvection`, `eddyAdvection` and `residualAdvection` hold the tendencies, with residual = mean + eddy. `columns` and `areaFraction` give the averaging area: model columns deeper than 2000 m whose time-mean BBL flow is prograde (3,558,406 columns, 84% of the area deeper than 2000 m).
- **How the tendencies were computed:**
  - They are computed in each model cell from the 2019–2021 means.
  - Total advection comes from the model's online advective fluxes, and mixing from its online mixing fluxes of temperature and salinity.
  - Mean advection is the advection of the mean temperature and salinity by the mean flow, with the model's own advection schemes; eddy advection is total minus mean.
  - Tendencies are converted to buoyancy with the equation of state's thermal and haline coefficients at the mean state.
  - In each column the cells are averaged over layers 0.1 h_BBL thick; the layers are then averaged over the columns, weighted by area.
- **`budgetRidge`:** the same computation for the ridge's 3D run, years 16–20. It uses the 37,500 columns within 150 km of the mid-slope on both flanks.

### `data/Figure4_EddyFlux.mat`

**`ridge`** — Figure 4c, d. The 3D ridge run, years 16–20.

| Variable | Size | Units | Description |
| --- | --- | --- | --- |
| `xKm` | 151 | km | Distance from the ridge crest, as in `section3D` |
| `heightAboveBottom` | 151 × 160 | m | Height of the model levels above the seafloor |
| `verticalFlux` | 151 × 160 | m² s⁻³ | Vertical eddy buoyancy flux, mean of w′b′ (definition below) |
| `slopeNormalFlux` | 151 × 160 | m² s⁻³ | Slope-normal eddy buoyancy flux, mean of w⊥′b′ (definition below) |
| `bblHeight` | 151 | m | Time-mean KPP BBL thickness |

- **Primes** are deviations from the mean over time and along the ridge.
- **w′b′** is the model's online-accumulated mean of wb, minus the part carried by the mean flow.
- **u′b′** is the across-ridge flux, computed from the daily snapshots.
- **w⊥′b′** = w′b′ cos α − u′b′ sin α, where α is the slope angle of the seafloor. It is positive away from the seafloor.

**`pacific`** — Figure 4e. Pacific simulation, 2019–2021.

| Variable | Size | Description |
| --- | --- | --- |
| `steepnessLower`, `steepnessUpper`, `steepnessCenter` | 20 | Bins of seafloor steepness \|∇h\|, an eighth of a decade wide; the centre is the geometric mean of the edges |
| `columns` | 20 | Model columns in each bin |
| `areaShare` | 20 | Each bin's fraction of the binned area |
| `upwardFractionVertical`, `upwardFractionSlopeNormal` | 20 | Fraction of the bin's area where the vertical or slope-normal flux, integrated over the bottom 500 m, is upward |

- **Columns:** seafloor deeper than 2000 m. The bins cover 98.8% of its area.
- **Fluxes:** the eddy fluxes are deviations from the 2019–2021 mean.
- **Vertical flux:** the online-accumulated mean of wb minus its mean-flow part, as for the ridge.
- **Horizontal fluxes F_x, F_y:** the online tracer transports through the cell faces minus the time-mean volume transports times the mean temperature and salinity at the faces. They are the time means of the products of the transport and tracer deviations.
- **Slope-normal flux:** (w′b′ + h_x F_x + h_y F_y) / √(1 + \|∇h\|²).

### `colormaps.mat`

| Variable | Used in |
| --- | --- |
| `balance256` | Vorticity in Figures 2a and 3a |
| `balance257` | Overturning in Figure 2b–e. The script samples its band colours from this map. |
| `balance81` | Figure 4c, d |
| `PuOr256` | Prograde velocity in Figure 2a |
| `PuOr100` | Prograde velocity in Figure 3b, c |
| `RdBu81` | Mixing tendency in Figure 2f, g, with the middle entry white |

- **Sources:** `balance` is from cmocean (Thyng et al., 2016, *Oceanography* 29(3), 9–13, doi:10.5670/oceanog.2016.66). PuOr and RdBu are ColorBrewer schemes (Brewer, colorbrewer2.org).
- **Orientation:** PuOr and RdBu are flipped, so orange and red are positive.
- **Interpolation:** each map has the number of entries given in its name, interpolated as the cmocean and cbrewer MATLAB functions do.
