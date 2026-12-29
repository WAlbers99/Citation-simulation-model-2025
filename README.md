# Adaptive flight control of a Cessna Citation with an aileron failure

Piloted MATLAB/Simulink simulation of a Cessna Citation 550 in which one aileron gets stuck in flight (a *hardover*). It compares three controllers:

| Controller | How it works |
| --- | --- |
| **Classical** | PI rate controllers on pitch, roll and yaw |
| **ANDI** (adaptive nonlinear dynamic inversion) | Inverts an onboard aerodynamic model that is identified online and relearned after a failure |
| **INDI** (incremental nonlinear dynamic inversion) | Uses measured angular accelerations and fixed control derivatives, so it needs no model update |

I made this for the TU Delft course AE4311 Nonlinear and Adaptive Flight Control. The Citation simulation model was supplied with the course. The controllers, online identification and fault monitoring are my work.

## Results

Response in the piloted test flights, from the moment the aileron jams:

| Controller | Peak roll angle | Outcome |
| --- | --- | --- |
| Classical | over 40° | Still rolling after 3 s, when the pilot had to countersteer |
| ANDI | 26° | Returned to nearly level before any pilot input |
| INDI | 35° | Returned to about 4° before any pilot input |

The figures for all flights are in [`processing/`](processing), in one folder per flight: `baseline_*` (no failure) and `failure_*`, for `rate`, `ndi` and `indi`.

## How it works

1. **Online identification.** Six recursive least squares estimators run in parallel, one for each force and moment coefficient (31 parameters in total).
2. **Fault monitoring.** The difference between the measured and predicted coefficients is tracked over a moving window. When its variance exceeds a threshold, the covariance matrix is reset so that the estimator can learn the new dynamics. Autocorrelation, moving square average and an adaptive forgetting factor are included as alternatives.
3. **Inner loop.** ANDI or INDI inverts the dynamics, so that each rotational axis behaves approximately like an integrator.
4. **Outer loop.** PI controllers track the pitch, roll and yaw rates. A sideslip controller provides the yaw rate reference.

## Getting started

### Requirements

- MATLAB and Simulink on Windows (the model was last saved in R2024b)
- Aerospace Blockset, for the FlightGear connection
- Simulink 3D Animation, for the joystick block
- DSP System Toolbox and Simscape Electrical, for a few signal and filter blocks
- [FlightGear](https://www.flightgear.org/), for the visuals
- A joystick or game controller. A virtual joystick is available in the `Pilot` subsystem.

### Run a flight

1. Open this folder in MATLAB, so that the `+` package folders are on the path.
2. Choose the controller in `init_project.m`: `INVERSION_CONTROLLER = Simulink.Parameter(0)` for ANDI, or `(1)` for INDI.
3. Start FlightGear with `runfg_c172.bat`. Change the installation path in the file if yours is different.
4. Open `Citation_FlightGear_v2.mdl` and run it. `initcit.m` and `init_project.m` run automatically.

The flight starts with the **classical** controller. Use the controller buttons during the flight:

| Button | Action |
| --- | --- |
| 1 | Switch to the ANDI or INDI controller (stays on until the simulation is restarted) |
| 2 | Trigger the aileron failure (stays on until the simulation is restarted) |
| 3 | Manual reset |

To analyze your own flights, save the logged data in `results/` and run the scripts from inside `processing/`. The original flight logs are not in the repository because of their size.

## Repository structure

| Path | Contents |
| --- | --- |
| `Citation_FlightGear_v2.mdl` | Main simulation: aircraft, identification, monitoring and controllers |
| `init_project.m` | Settings for the controllers, monitoring and identification |
| `initcit.m` | Aircraft data and trim condition (supplied with the course) |
| `+LSE_funcs/` | Recursive least squares and adaptive forgetting factor |
| `+monitoring_funcs/` | The three fault monitoring metrics |
| `+embedded_funcs/` | Packing and unpacking of parameters and covariances |
| `processing/flight_analyzing.m` | Generates the test flight figures |
| `processing/monitoring_param.m` | Compares the monitoring methods |

The functions in the `+` folders are copied into MATLAB Function blocks in the Simulink model. If you change one, update the matching block too.

## Notes

- The simulated flights use the 2023 course trim data: 120 m/s, 7500 m altitude and 4500 kg.
- In the model, a failed aileron halves the aileron effectiveness and adds a constant offset, set by `Hardover condition` in the `failure` subsystem.

## Credits

The Citation 550 simulation model comes from the Control and Simulation group at Delft University of Technology (Clark Borst, 2004; Coen de Visser, 2022). The adaptive forgetting factor follows Fortescue, Kershenbaum and Ydstie, *Implementation of self-tuning regulators with variable forgetting factors*, Automatica 17(6), 1981.
