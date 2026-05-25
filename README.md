# Smart Greenhouse — Signal Processing Application
### Signal Systems Course | Group Assignment | May 2026

---

## 👥 Team Members

| # | Name | Module Responsibility |
|---|------|----------------------|
| 1 | Member 1 | `generate_signals.m` — Sensor signal design (Weeks 1–4) |
| 2 | Member 2 | `lti_operations.m` — LTI convolution, shifting, scaling |
| 3 | Member 3 | `fourier_analysis.m` — FFT, spectra, dominant frequencies |
| 4 | Member 4 | `mixed_signals.m` — Sensor fusion, smart alert engine |
| 5 | Member 5 | `laplace_analysis.m` — Control loop, stability, Bode |
| 6 | Member 6 | `SmartGreenhouseApp.mlapp` — GUI, demo, integration |

---

## 🌿 Chosen Domain: Smart Greenhouse

**Sensors modeled:**
- 🌱 **Soil Moisture** [%] — daily evapotranspiration cycle + irrigation pulses
- 🌡 **Temperature** [°C] — diurnal sinusoid + heater step activation
- 💧 **Humidity** [%RH] — exponential decay after misting (LTI first-order response)
- 🌫 **CO₂ Level** [ppm] — superposition of photosynthesis, respiration, and ventilation
- ☀️ **Light Intensity** [lux] — half-wave rectified sinusoid + artificial grow lights

---

## 📁 Project Structure

```
signal_system_project/
├── SmartGreenhouseApp.mlapp      ← Interactive GUI (App Designer) ⭐ MAIN
├── main_greenhouse.m             ← Standalone script (generates all 12 figures)
├── modules/
│   ├── generate_signals.m        ← Sensor signal generators (Week 1–4)
│   ├── lti_operations.m          ← Convolution, impulse response, shifting (Week 1–4)
│   ├── fourier_analysis.m        ← FFT, filtering, PSD (Weeks 6–9)
│   ├── mixed_signals.m           ← Sensor fusion, alerts (Weeks 10–12)
│   └── laplace_analysis.m        ← Transfer functions, stability (Week 13)
└── README.md
```

---

## ▶ How to Run

### Option A — Interactive GUI (Recommended, extra credit)
```matlab
% In MATLAB Command Window:
cd('path/to/signal_system_project')
SmartGreenhouseApp
```
Then select a scenario and click **▶ Run Simulation**.

### Option B — Script (generates all 12 figures at once)
```matlab
cd('path/to/signal_system_project')
main_greenhouse
```

**Requirements:** MATLAB R2022b+, Signal Processing Toolbox, Control System Toolbox.

---

## 📚 Syllabus Coverage Map

### Weeks 1–4: Time-Domain LTI Systems

| Concept | Implementation | File |
|---------|---------------|------|
| Impulse response | `h(t) = (1/τ)e^{-t/τ}` — RC low-pass filter | `lti_operations.m` |
| Convolution | `y(t) = x(t) ∗ h(t)` via MATLAB `conv()` | `lti_operations.m` |
| Time shifting | 2-hour delay of soil moisture signal | `lti_operations.m` |
| Amplitude scaling | Sandy / loamy / clay soil simulation | `lti_operations.m` |
| Superposition | `T{ax₁+bx₂} = aT{x₁} + bT{x₂}` numerical verification | `lti_operations.m` |
| Elementary signals | Steps, sinusoids, decaying exponentials, Gaussian pulses | `generate_signals.m` |

### Weeks 6–9: Fourier Representation

| Concept | Implementation | File |
|---------|---------------|------|
| FFT | One-sided amplitude spectrum of all 5 sensors | `fourier_analysis.m` |
| Hanning window | Applied to reduce spectral leakage | `fourier_analysis.m` |
| Dominant frequencies | `findpeaks()` identifies diurnal peaks (1–2 cycles/day) | `fourier_analysis.m` |
| Spectral comparison | Before vs. after LTI low-pass filtering | `fourier_analysis.m` |
| FIR bandpass filter | Window method, extracts diurnal CO₂ / moisture cycles | `fourier_analysis.m` |
| PSD | Welch method for soil moisture | `fourier_analysis.m` |

### Weeks 10–12: Mixed Signal Applications

| Concept | Implementation | File |
|---------|---------------|------|
| Mixed signal class | Periodic + step + exponential decay + noise | `generate_signals.m` |
| Fourier-based denoising | Frequency-domain zeroing of high-freq bins | `mixed_signals.m` |
| Sensor fusion | Weighted composite health index [0–100] | `mixed_signals.m` |
| Growth scoring | Gaussian/sigmoid favorability model per sensor | `mixed_signals.m` |
| Smart decisions | 4-rule alert engine with physical thresholds | `mixed_signals.m` |
| Cross-correlation | Moisture ↔ temperature lag detection | `mixed_signals.m` |

### Week 13: Laplace Transform

| Concept | Implementation | File |
|---------|---------------|------|
| Transfer function | `H(s) = K/(τs+1)` — plant, `C(s) = Kc(Tis+1)/(Tis)` — PI controller | `laplace_analysis.m` |
| Closed-loop | `T(s) = L(s)/(1+L(s))` — temperature control loop | `laplace_analysis.m` |
| Pole-zero analysis | `pole()`, `zero()` — stability assessment | `laplace_analysis.m` |
| Step response | `step()` — rise time, settling, overshoot | `laplace_analysis.m` |
| Bode plot | `bode()` — gain/phase margins | `laplace_analysis.m` |
| h(t) ↔ H(s) bridge | Shows Week 1–4 impulse response = inverse Laplace of H(s) | `laplace_analysis.m` |

---

## 📊 Figures Generated (main_greenhouse.m)

| Fig | Title | Concept |
|-----|-------|---------|
| 1 | Sensor Time-Domain Signals (raw vs filtered) | Week 1–4 |
| 2 | Impulse Response & Convolution | Week 2–3 |
| 3 | Time Shifting, Scaling & Superposition | Week 3–4 |
| 4 | FFT Spectra — All Sensors | Week 6–7 |
| 5 | Spectral Comparison (before/after filter) | Week 8–9 |
| 6 | Bandpass Filter — Diurnal Cycle Extraction | Week 10–11 |
| 7 | Composite Index & Growth Favorability | Week 10–12 |
| 8 | Cross-Correlation: Moisture ↔ Temperature | Week 11–12 |
| 9 | Pole-Zero Map + Step Response | Week 13 |
| 10 | Bode Plot — Open-Loop | Week 13 |
| 11 | Laplace ↔ Time-Domain Bridge | Week 13 |
| 12 | Smart Alert Dashboard | Week 12 |

---

## 🎮 App Designer Tabs

| Tab | Content |
|-----|---------|
| 📡 Sensor Dashboard | Live time-domain plots for all 5 sensors (raw + filtered) |
| ⚙ LTI System | Impulse response, convolution, shifting, scaling, superposition |
| 〜 Fourier | FFT spectra, dominant frequency markers, bandpass output |
| 🔀 Mixed Signals | Composite index, growth score, smart alerts, cross-correlation |
| 📐 Laplace | Pole-zero map, step response, Bode plot, gain/phase margins |

---

## 🧠 Key Signal Processing Concepts Demonstrated

```
Elementary Signals:  x(t) = A·sin(ωt+φ) + B·u(t-t₀) + C·e^(-t/τ)·u(t)
LTI Convolution:     y(t) = x(t) ∗ h(t)  where  h(t) = (1/τ)e^(-t/τ)
Fourier Transform:   X(f) = ∫ x(t)·e^(-j2πft) dt  [implemented via FFT]
Laplace Transform:   H(s) = 1/(τs+1)  [RC filter in s-domain]
Control Loop:        T(s) = C(s)·G(s)·H(s) / (1 + C(s)·G(s)·H(s))
```

---

## ⚠ Notes

- Tested on MATLAB R2023b. Some features require Signal Processing Toolbox.
- If Control System Toolbox is unavailable, `laplace_analysis.m` will error — comment out that section in `main_greenhouse.m`.
- Random noise is seeded by MATLAB's default RNG; results vary slightly per run.
