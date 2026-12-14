# EddyAbyssalOverturning

Model output and MATLAB scripts for Figures 2–4 of H. Wei, A. L. Stewart, J. C. McWilliams, P. Damien and J. Molemaker, *Eddy-Structured Abyssal Overturning and Diapycnal Flux near the Seafloor*.

## Usage

Open MATLAB in this folder and run `Plot_Figure2`, `Plot_Figure3` or `Plot_Figure4`. Each script saves its figure in `figures/`. No toolboxes are needed; tested with MATLAB R2024a and R2025b.

## Contents

- `Plot_Figure2.m`, `Plot_Figure3.m`, `Plot_Figure4.m`: plotting scripts
- `data/`: model output shown in the figures, from UCLA-ROMS simulations of an idealized mid-ocean ridge and the Pacific
- `colormaps.mat`: colour maps (cmocean and ColorBrewer)
- `figures/`: the figures as drawn by the scripts
- [`DATA.md`](DATA.md): the simulations, and the variables and units in each file
