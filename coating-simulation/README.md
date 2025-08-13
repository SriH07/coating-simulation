# MATLAB Coating Simulation – Evaporation During Spray

This MATLAB script simulates a coating process with solvent evaporation occurring only during the spray phase.  
It calculates Loss on Drying (LOD), solids accumulation, and volatiles accumulation over time.

---

## 📜 Features
- Adjustable **relative humidity (RH)** and **temperature (°C)**
- Multiple spray rates and durations
- Flash evaporation and mass transfer flux evaporation models
- Tracks solids, volatiles, and LOD
- Produces two plots:
  - LOD (%) vs Time
  - Solids & Volatiles (kg) vs Time

---

## 🛠 How to Run

### Default Run
In MATLAB:
```matlab
rh_coati(0.32, 38); % RH = 32%, Temp = 38°C

