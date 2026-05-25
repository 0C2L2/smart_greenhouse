% ==========================================================================
% MAIN_GREENHOUSE.M  -  Smart Greenhouse Signal Processing Application
% ==========================================================================
% AUTHORS  : Team of 6 – Signal Systems Course
% DATE     : May 2026
% MATLAB   : R2022b or later (Signal Processing Toolbox + Control Toolbox)
%
% DESCRIPTION:
%   Standalone entry-point script that orchestrates all four processing
%   modules and generates a comprehensive set of publication-quality figures
%   covering every syllabus requirement (Weeks 1–13).
%
% HOW TO RUN:
%   1. Open MATLAB and navigate to the project root folder.
%   2. Run:  >> main_greenhouse
%   3. Alternatively open SmartGreenhouseApp.mlapp for the interactive GUI.
%
% FIGURES GENERATED:
%   Fig 1 : All sensor signals – time domain (raw vs filtered)
%   Fig 2 : Impulse response + convolution demonstration
%   Fig 3 : Time shifting and superposition verification
%   Fig 4 : FFT magnitude spectra (all sensors)
%   Fig 5 : Spectral comparison before/after filtering
%   Fig 6 : Bandpass filter – CO2 and soil moisture diurnal extraction
%   Fig 7 : Multi-sensor composite + growth favorability index
%   Fig 8 : Cross-correlation (moisture vs temperature)
%   Fig 9 : Pole-zero plot + step response (Laplace)
%   Fig 10: Bode plot – open-loop frequency response
%   Fig 11: Laplace ↔ Time-domain bridge (h(t) and H(jω))
%   Fig 12: Smart alert dashboard
% ==========================================================================

clear; clc; close all;

% ── Add modules folder to path ───────────────────────────────────────────
script_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(script_dir, 'modules'));

fprintf('╔══════════════════════════════════════════════════════════╗\n');
fprintf('║     SMART GREENHOUSE – Signal Processing Application     ║\n');
fprintf('║            Weeks 1–13 | Signal Systems Course            ║\n');
fprintf('╚══════════════════════════════════════════════════════════╝\n\n');

% ── Global plot style ────────────────────────────────────────────────────
set(0, 'DefaultFigureColor',     [0.08 0.09 0.12]);
set(0, 'DefaultAxesColor',       [0.10 0.12 0.16]);
set(0, 'DefaultAxesFontColor',   [0.90 0.92 0.95]);
set(0, 'DefaultAxesGridColor',   [0.25 0.28 0.35]);
set(0, 'DefaultAxesXColor',      [0.65 0.70 0.80]);
set(0, 'DefaultAxesYColor',      [0.65 0.70 0.80]);
set(0, 'DefaultTextColor',       [0.90 0.92 0.95]);
set(0, 'DefaultLineLineWidth',   1.6);
set(0, 'DefaultAxesFontSize',    10);
set(0, 'DefaultAxesFontName',    'Segoe UI');

% Color palette (one per sensor + extras)
C = struct();
C.moisture = [0.13 0.59 0.95];    % Blue
C.temp     = [1.00 0.34 0.13];    % Orange-red
C.humidity = [0.00 0.74 0.83];    % Cyan
C.co2      = [0.30 0.69 0.31];    % Green
C.light    = [1.00 0.76 0.03];    % Amber
C.filtered = [0.94 0.27 0.60];    % Pink
C.alert    = [1.00 0.42 0.42];    % Red-alert
C.growth   = [0.56 0.87 0.40];    % Light green

% ── Step 1: Generate sensor signals ─────────────────────────────────────
fprintf('► [1/5] Generating sensor signals...\n');

Fs      = 1/10;                      % 0.1 Hz → 1 sample every 10 seconds
t       = 0 : (1/Fs) : 86400;       % One full day [0, 86400 s]
t_hrs   = t / 3600;

signals = generate_signals(t, 'normal');

% ── Step 2: LTI operations ───────────────────────────────────────────────
fprintf('► [2/5] Running LTI operations (impulse response, convolution)...\n');
lti = lti_operations(signals);

% ── Step 3: Fourier analysis ─────────────────────────────────────────────
fprintf('► [3/5] Performing Fourier analysis...\n');
fa = fourier_analysis(signals, lti);

% ── Step 4: Mixed signals + smart decisions ──────────────────────────────
fprintf('► [4/5] Running multi-sensor fusion and smart decision engine...\n');
ms = mixed_signals(signals, lti, fa);

% ── Step 5: Laplace / control analysis ───────────────────────────────────
fprintf('► [5/5] Executing Laplace transform & stability analysis...\n');
la = laplace_analysis(signals);

fprintf('\n✓ All modules complete. Generating figures...\n\n');

% ==========================================================================
%                        F I G U R E   1
%   All Sensor Time-Domain Signals (Raw vs LTI-Filtered)
% ==========================================================================
f1 = figure(1);
f1.Name = 'Fig 1: Sensor Time-Domain Signals';
f1.Position = [50 50 1400 820];
sgtitle('Smart Greenhouse — Sensor Signals (Raw vs LTI Filtered)', ...
    'FontSize', 15, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

sensor_fields  = signals.meta.fields;
sensor_names   = signals.meta.names;
sensor_units   = signals.meta.units;
sensor_colors  = {C.moisture, C.temp, C.humidity, C.co2, C.light};
hour_ticks     = 0:4:24;

for k = 1:5
    ax = subplot(5, 1, k);
    hold on; grid on; box on;

    raw_sig  = signals.(sensor_fields{k});
    filt_sig = lti.filtered.(sensor_fields{k});

    patch([t_hrs, fliplr(t_hrs)], ...
          [raw_sig, fliplr(filt_sig)], ...
          sensor_colors{k}, 'FaceAlpha', 0.08, 'EdgeColor', 'none');

    plot(t_hrs, raw_sig,  'Color', [sensor_colors{k}, 0.45], ...
         'LineWidth', 1.0, 'DisplayName', 'Raw');
    plot(t_hrs, filt_sig, 'Color', sensor_colors{k}, ...
         'LineWidth', 2.0, 'DisplayName', 'LTI Filtered');

    ylabel(sprintf('%s\n[%s]', sensor_names{k}, sensor_units{k}), ...
           'FontSize', 9, 'FontWeight', 'bold');
    set(ax, 'XLim', [0 24], 'XTick', hour_ticks, 'GridAlpha', 0.25);

    if k < 5
        set(ax, 'XTickLabel', {});
    else
        xlabel('Time [hours]', 'FontSize', 10);
    end

    lg = legend('Location', 'northeast', 'FontSize', 8);
    lg.Color = [0.1 0.12 0.16];
    lg.TextColor = [0.9 0.92 0.95];
end

% ==========================================================================
%                        F I G U R E   2
%   LTI Impulse Response + Convolution (Weeks 1–4)
% ==========================================================================
f2 = figure(2);
f2.Name = 'Fig 2: Impulse Response & Convolution';
f2.Position = [80 80 1300 700];
sgtitle('LTI System Analysis — Impulse Response & Convolution (Weeks 1–4)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

% Sub-plot 2a: Impulse response h(t)
ax2a = subplot(2,2,1);
t_h_min = lti.t_h / 60;    % Convert to minutes
plot(t_h_min, lti.h * lti.tau, 'Color', C.humidity, 'LineWidth', 2);
hold on; grid on;
xline(lti.tau/60, '--', sprintf('τ = %.0f min', lti.tau/60), ...
    'Color', C.alert, 'LabelVerticalAlignment', 'bottom', 'FontSize', 9);
title('RC Low-Pass Filter: Impulse Response h(t)', 'FontSize', 10);
xlabel('Time [min]'); ylabel('h(t) · τ [normalized]');
text(0.6, 0.7, sprintf('h(t) = \\frac{1}{\\tau}e^{-t/\\tau}', ''), ...
    'Units','normalized','FontSize',11,'Color',[0.9 0.9 0.9]);
annotation_box(ax2a, sprintf('τ = %d s (%.0f min)\nRC low-pass filter\nmodels thermal lag', ...
    lti.tau, lti.tau/60));

% Sub-plot 2b: Convolution – soil moisture raw vs filtered
ax2b = subplot(2,2,2);
hold on; grid on;
plot(t_hrs, signals.soil_moisture, 'Color', [C.moisture, 0.4], ...
    'LineWidth', 1.2, 'DisplayName', 'x(t) raw');
plot(t_hrs, lti.filtered.soil_moisture, 'Color', C.moisture, ...
    'LineWidth', 2.2, 'DisplayName', 'y(t) = x(t)*h(t)');
title('Convolution: Soil Moisture y(t) = x(t) ∗ h(t)', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Soil Moisture [%]');
set(ax2b, 'XLim', [0 24], 'XTick', hour_ticks);
legend('Location','northeast','FontSize',8,'Color',[0.1 0.12 0.16],'TextColor',[0.9 0.92 0.95]);

% Sub-plot 2c: Convolution – temperature
ax2c = subplot(2,2,3);
hold on; grid on;
plot(t_hrs, signals.temperature, 'Color', [C.temp, 0.4], ...
    'LineWidth', 1.2, 'DisplayName', 'x(t) raw');
plot(t_hrs, lti.filtered.temperature, 'Color', C.temp, ...
    'LineWidth', 2.2, 'DisplayName', 'y(t) = x(t)*h(t)');
title('Convolution: Temperature y(t) = x(t) ∗ h(t)', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Temperature [°C]');
set(ax2c, 'XLim', [0 24], 'XTick', hour_ticks);
legend('Location','northeast','FontSize',8,'Color',[0.1 0.12 0.16],'TextColor',[0.9 0.92 0.95]);

% Sub-plot 2d: Noise removed (difference signal)
ax2d = subplot(2,2,4);
hold on; grid on;
noise_removed = signals.soil_moisture - lti.filtered.soil_moisture;
plot(t_hrs, noise_removed, 'Color', C.alert, 'LineWidth', 1.4);
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 1);
title('Noise Extracted: x(t) − y(t)', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Noise [%]');
set(ax2d, 'XLim', [0 24], 'XTick', hour_ticks);
text(0.02, 0.92, sprintf('σ_{noise} = %.2f%%', std(noise_removed)), ...
    'Units','normalized','FontSize',9,'Color', C.alert);

% ==========================================================================
%                        F I G U R E   3
%   Time Shifting, Scaling & Superposition (Weeks 1–4)
% ==========================================================================
f3 = figure(3);
f3.Name = 'Fig 3: Shifting, Scaling & Superposition';
f3.Position = [110 110 1300 700];
sgtitle('LTI Properties — Shifting, Scaling & Superposition Verification (Weeks 1–4)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

% Sub-plot 3a: Time shifting
ax3a = subplot(2,2,1);
hold on; grid on;
plot(t_hrs, lti.shifted.original, 'Color', C.moisture, 'LineWidth', 2, ...
    'DisplayName', 'x(t) original');
plot(t_hrs, lti.shifted.shifted,  'Color', C.light,    'LineWidth', 2, ...
    'DisplayName', sprintf('x(t−%.0fh) shifted', lti.shifted.delay_hrs));
title(sprintf('Time Shifting: x(t − %d h)', lti.shifted.delay_hrs), 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Soil Moisture [%]');
set(ax3a, 'XLim', [0 24], 'XTick', hour_ticks);
legend('FontSize',8,'Color',[0.1 0.12 0.16],'TextColor',[0.9 0.92 0.95]);

% Sub-plot 3b: Amplitude scaling (soil types)
ax3b = subplot(2,2,2);
hold on; grid on;
scale_colors = {C.light, C.moisture, C.temp};
for k = 1:3
    sig_k = lti.scaled.signals{k} + lti.scaled.mean_val;
    plot(t_hrs, sig_k, 'Color', scale_colors{k}, 'LineWidth', 1.8, ...
        'DisplayName', lti.scaled.labels{k});
end
title('Amplitude Scaling: Different Soil Types', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Soil Moisture [%]');
set(ax3b, 'XLim', [0 24], 'XTick', hour_ticks);
legend('FontSize',8,'Color',[0.1 0.12 0.16],'TextColor',[0.9 0.92 0.95]);

% Sub-plot 3c: Superposition LHS vs RHS
ax3c = subplot(2,2,3);
hold on; grid on;
t_sub = t_hrs(1:min(500,end));
plot(t_sub, ms.composite(1:length(t_sub)), 'Color', [C.moisture, 0.5], ...
    'LineWidth', 1, 'DisplayName', 'Composite Index');
yline(mean(ms.composite), '--', sprintf('Mean = %.1f', mean(ms.composite)), ...
    'Color', C.growth, 'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');
title('Composite Greenhouse Index (All Sensors Superposed)', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Index [0–100]');
set(ax3c, 'XLim', [0 t_sub(end)]);
legend('FontSize',8,'Color',[0.1 0.12 0.16],'TextColor',[0.9 0.92 0.95]);

% Sub-plot 3d: Superposition numerical verification
ax3d = subplot(2,2,4);
hold on; grid on;
lhs_plot = lti.superpos.lhs(1:min(1000,end));
rhs_plot = lti.superpos.rhs(1:min(1000,end));
t_sp = t_hrs(1:length(lhs_plot));
plot(t_sp, lhs_plot, 'Color', C.humidity, 'LineWidth', 2.0, ...
    'DisplayName', 'T{ax₁+bx₂} (LHS)');
plot(t_sp, rhs_plot, '--', 'Color', C.alert,   'LineWidth', 1.5, ...
    'DisplayName', 'aT{x₁}+bT{x₂} (RHS)');
title('Superposition Verification: LHS ≈ RHS', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('Amplitude');
set(ax3d, 'XLim', [0 t_sp(end)]);
text(0.05, 0.08, sprintf('Max |error| = %.2e', lti.superpos.error), ...
    'Units','normalized','FontSize',9,'Color', C.growth, 'FontWeight','bold');
legend('FontSize',8,'Color',[0.1 0.12 0.16],'TextColor',[0.9 0.92 0.95]);

% ==========================================================================
%                        F I G U R E   4
%   FFT Magnitude Spectra — All Sensors (Weeks 6–9)
% ==========================================================================
f4 = figure(4);
f4.Name = 'Fig 4: FFT Spectra – All Sensors';
f4.Position = [140 140 1400 820];
sgtitle('Fourier Analysis — Magnitude Spectra of All Sensors (Weeks 6–9)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

cpd_lim = 6;    % Show 0–6 cycles per day
cpd_ticks = 0:1:cpd_lim;
cpd_labels = {'DC','1/day','2/day','3/day','4/day','5/day','6/day'};

for k = 1:5
    fname = sensor_fields{k};
    ax = subplot(5, 1, k);
    hold on; grid on; box on;

    spec      = fa.spectra.(fname);
    f_cpd     = fa.f_cpd;
    mask      = f_cpd <= cpd_lim;

    % Fill under spectrum
    area(f_cpd(mask), spec(mask), 'FaceColor', sensor_colors{k}, ...
        'FaceAlpha', 0.25, 'EdgeColor', 'none');
    plot(f_cpd(mask), spec(mask), 'Color', sensor_colors{k}, 'LineWidth', 1.8);

    % Mark dominant peaks
    dom_f  = fa.dominant.(fname).f_cpd;
    dom_a  = fa.dominant.(fname).amp;
    for p = 1:min(3, length(dom_f))
        if dom_f(p) <= cpd_lim && dom_f(p) > 0.05
            stem(dom_f(p), dom_a(p)*1.05, 'Color', C.alert, ...
                'LineWidth', 1.5, 'Marker', 'v', 'MarkerSize', 6);
            text(dom_f(p)+0.05, dom_a(p)*1.10, ...
                sprintf('%.2f cpd', dom_f(p)), ...
                'FontSize', 7.5, 'Color', C.alert);
        end
    end

    ylabel(sprintf('%s\n[%s]', sensor_names{k}, sensor_units{k}), 'FontSize', 8);
    set(ax, 'XLim', [0 cpd_lim], 'XTick', cpd_ticks, 'GridAlpha', 0.25);

    if k < 5
        set(ax, 'XTickLabel', {});
    else
        set(ax, 'XTickLabel', cpd_labels);
        xlabel('Frequency [cycles/day]', 'FontSize', 10);
    end
end

% ==========================================================================
%                        F I G U R E   5
%   Spectral Comparison: Before vs After LTI Filter (Week 7–9)
% ==========================================================================
f5 = figure(5);
f5.Name = 'Fig 5: Spectral Comparison (Before/After Filter)';
f5.Position = [170 170 1300 700];
sgtitle('Spectral Comparison: Before vs After LTI Low-Pass Filtering (Weeks 7–9)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

sensors_to_compare = {'soil_moisture','temperature','co2','light'};
labels_cmp = {'Soil Moisture','Temperature','CO₂','Light'};
colors_cmp = {C.moisture, C.temp, C.co2, C.light};

for k = 1:4
    fname = sensors_to_compare{k};
    ax = subplot(2, 2, k);
    hold on; grid on; box on;

    mask = fa.f_cpd <= 8;
    spec_raw  = fa.spectra.(fname);
    spec_filt = fa.spectra_filt.(fname);

    plot(fa.f_cpd(mask), spec_raw(mask),  '--', 'Color', [colors_cmp{k}, 0.5], ...
        'LineWidth', 1.4, 'DisplayName', 'Before filter');
    plot(fa.f_cpd(mask), spec_filt(mask), '-',  'Color', colors_cmp{k}, ...
        'LineWidth', 2.0, 'DisplayName', 'After LTI filter');

    title(labels_cmp{k}, 'FontSize', 10, 'FontWeight', 'bold');
    xlabel('Frequency [cycles/day]'); ylabel('Amplitude');
    set(ax, 'XLim', [0 8]);
    lg = legend('FontSize', 8);
    lg.Color = [0.1 0.12 0.16]; lg.TextColor = [0.9 0.92 0.95];
end

% ==========================================================================
%                        F I G U R E   6
%   Bandpass Filter: Diurnal Cycle Extraction (Week 10–12)
% ==========================================================================
f6 = figure(6);
f6.Name = 'Fig 6: Bandpass Filter – Diurnal Cycle Extraction';
f6.Position = [200 200 1300 700];
sgtitle('Bandpass Filter — Extracting Diurnal Cycles from CO₂ & Moisture (Weeks 10–12)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

% Top row: CO2
ax6a = subplot(2,2,1);
hold on; grid on;
plot(t_hrs, fa.bandpass.co2_raw,      'Color', [C.co2, 0.45], 'LineWidth', 1.2, 'DisplayName','Raw CO₂');
plot(t_hrs, fa.bandpass.co2_filtered, 'Color', C.co2,          'LineWidth', 2.2, 'DisplayName','Bandpass Filtered');
title('CO₂: Raw vs Bandpass Filtered', 'FontSize', 10);
xlabel('Time [hours]'); ylabel('CO₂ [ppm]');
set(ax6a, 'XLim', [0 24], 'XTick', hour_ticks);
lg6a = legend('FontSize',8); lg6a.Color=[0.1 0.12 0.16]; lg6a.TextColor=[0.9 0.92 0.95];

ax6b = subplot(2,2,2);
hold on; grid on;
mask6 = fa.f_cpd <= 6;
area(fa.f_cpd(mask6), fa.spectra.co2(mask6),          'FaceColor',[C.co2,0.25], 'EdgeColor','none');
area(fa.f_cpd(mask6), fa.bandpass.co2_spectrum(mask6), 'FaceColor',[C.co2,0.55], 'EdgeColor','none');
plot(fa.f_cpd(mask6), fa.spectra.co2(mask6),          'Color',[C.co2,0.6],'LineWidth',1.4,'DisplayName','|X(f)| raw');
plot(fa.f_cpd(mask6), fa.bandpass.co2_spectrum(mask6), 'Color',C.co2,      'LineWidth',2.0,'DisplayName','|X(f)| bandpass');
xline(fa.bandpass.f_low_cpd,  '--', 'Color',[0.8 0.8 0.8],'LabelVerticalAlignment','bottom','FontSize',8);
xline(fa.bandpass.f_high_cpd, '--', 'Color',[0.8 0.8 0.8],'LabelVerticalAlignment','bottom','FontSize',8);
title('CO₂ Spectrum: Raw vs Bandpass', 'FontSize', 10);
xlabel('Frequency [cycles/day]'); ylabel('Amplitude');
set(ax6b,'XLim',[0 6]);
lg6b=legend('FontSize',8); lg6b.Color=[0.1 0.12 0.16]; lg6b.TextColor=[0.9 0.92 0.95];

% Bottom row: Soil Moisture
ax6c = subplot(2,2,3);
hold on; grid on;
plot(t_hrs, fa.bandpass.moist_raw,      'Color',[C.moisture,0.45],'LineWidth',1.2,'DisplayName','Raw Moisture');
plot(t_hrs, fa.bandpass.moist_filtered, 'Color',C.moisture,        'LineWidth',2.2,'DisplayName','Bandpass Filtered');
title('Soil Moisture: Raw vs Bandpass Filtered','FontSize',10);
xlabel('Time [hours]'); ylabel('Moisture [%]');
set(ax6c,'XLim',[0 24],'XTick',hour_ticks);
lg6c=legend('FontSize',8); lg6c.Color=[0.1 0.12 0.16]; lg6c.TextColor=[0.9 0.92 0.95];

ax6d = subplot(2,2,4);
hold on; grid on;
% FIR filter frequency response
[H_fir, w_fir] = freqz(fa.bandpass.b_fir, 1, 2048, lti.Fs);
f_fir_cpd = (w_fir/(2*pi)) * 86400;
plot(f_fir_cpd, 20*log10(abs(H_fir)+eps), 'Color', C.humidity, 'LineWidth', 2);
xline(fa.bandpass.f_low_cpd,  '--','f_{low}','Color',C.alert,'FontSize',8);
xline(fa.bandpass.f_high_cpd, '--','f_{high}','Color',C.alert,'FontSize',8);
title('FIR Bandpass Filter Frequency Response','FontSize',10);
xlabel('Frequency [cycles/day]'); ylabel('Magnitude [dB]');
set(ax6d,'XLim',[0 8],'YLim',[-80 5]);

% ==========================================================================
%                        F I G U R E   7
%   Composite Index + Growth Favorability + Alerts (Weeks 10–12)
% ==========================================================================
f7 = figure(7);
f7.Name = 'Fig 7: Composite Index & Growth Favorability';
f7.Position = [230 230 1300 720];
sgtitle('Multi-Sensor Fusion — Composite Index & Plant Growth Score (Weeks 10–12)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

ax7a = subplot(3,1,1);
hold on; grid on;
patch([t_hrs, fliplr(t_hrs)], [ms.composite, zeros(1,length(t_hrs))], ...
    C.humidity, 'FaceAlpha', 0.15, 'EdgeColor','none');
plot(t_hrs, ms.composite, 'Color', C.humidity, 'LineWidth', 2);
yline(ms.composite_mean, '--', sprintf('Mean = %.1f', ms.composite_mean), ...
    'Color', C.alert, 'LineWidth', 1.5, 'LabelVerticalAlignment','bottom');
title('Composite Greenhouse Health Index [0–100]','FontSize',10);
ylabel('Index'); set(ax7a,'XLim',[0 24],'XTick',hour_ticks,'YLim',[0 100]);

ax7b = subplot(3,1,2);
hold on; grid on;
patch([t_hrs, fliplr(t_hrs)], [ms.growth_index, zeros(1,length(t_hrs))], ...
    C.growth, 'FaceAlpha', 0.20, 'EdgeColor','none');
plot(t_hrs, ms.growth_index, 'Color', C.growth, 'LineWidth', 2);
yline(mean(ms.growth_index),'--', sprintf('Mean = %.1f', mean(ms.growth_index)), ...
    'Color', C.light, 'LabelVerticalAlignment','bottom');
title('Plant Growth Favorability Index [0–100]','FontSize',10);
ylabel('Score'); set(ax7b,'XLim',[0 24],'XTick',hour_ticks,'YLim',[0 100]);

ax7c = subplot(3,1,3);
hold on; grid on;
norm_sm  = (ms.denoised.soil_moisture - min(ms.denoised.soil_moisture)) / range(ms.denoised.soil_moisture);
norm_tmp = (ms.denoised.temperature   - min(ms.denoised.temperature))   / range(ms.denoised.temperature);
norm_co2 = (ms.denoised.co2           - min(ms.denoised.co2))           / range(ms.denoised.co2);
plot(t_hrs, norm_sm,  'Color', C.moisture, 'LineWidth', 1.8, 'DisplayName', 'Moisture (norm)');
plot(t_hrs, norm_tmp, 'Color', C.temp,     'LineWidth', 1.8, 'DisplayName', 'Temperature (norm)');
plot(t_hrs, norm_co2, 'Color', C.co2,      'LineWidth', 1.8, 'DisplayName', 'CO₂ (norm)');
title('Normalized Sensor Overlay (Denoised)','FontSize',10);
xlabel('Time [hours]'); ylabel('Normalized [0–1]');
set(ax7c,'XLim',[0 24],'XTick',hour_ticks);
lg7c=legend('FontSize',8,'Location','northeast'); lg7c.Color=[0.1 0.12 0.16]; lg7c.TextColor=[0.9 0.92 0.95];

% ==========================================================================
%                        F I G U R E   8
%   Cross-Correlation: Moisture vs Temperature (Week 10–12)
% ==========================================================================
f8 = figure(8);
f8.Name = 'Fig 8: Cross-Correlation Analysis';
f8.Position = [260 260 1100 500];
sgtitle('Cross-Correlation: Soil Moisture ↔ Temperature (Weeks 10–12)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

ax8 = axes;
hold on; grid on;
lag_hrs = ms.xcorr.lags_s / 3600;
plot(lag_hrs, ms.xcorr.values, 'Color', C.humidity, 'LineWidth', 2);
xline(0, '--', 'Color',[0.6 0.6 0.6], 'LineWidth', 1);
xline(ms.xcorr.peak_lag_h, '-', sprintf('Peak lag = %.1f h', ms.xcorr.peak_lag_h), ...
    'Color', C.alert, 'LineWidth', 1.8, 'LabelVerticalAlignment','bottom','FontSize',9);
xlabel('Lag [hours]'); ylabel('Normalized Cross-Correlation');
set(ax8, 'XLim', [-12 12]);
text(0.05, 0.10, ...
    'Negative correlation → moisture drops when temperature rises (evapotranspiration)', ...
    'Units','normalized','FontSize',8.5,'Color',[0.75 0.85 0.75]);

% ==========================================================================
%                        F I G U R E   9
%   Pole-Zero Plot + Step Response (Week 13 — Laplace)
% ==========================================================================
f9 = figure(9);
f9.Name = 'Fig 9: Laplace – Pole-Zero & Step Response';
f9.Position = [290 290 1300 600];
sgtitle('Laplace Transform — Pole-Zero Map & Closed-Loop Step Response (Week 13)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

% Pole-zero plot
ax9a = subplot(1, 2, 1);
hold on; grid on; axis equal;
pz = allmargin(la.sys_cl);

poles_cl = la.poles;
zeros_cl = la.zeros;

% Draw stability boundary
theta = linspace(0, 2*pi, 300);
xline(0, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.2);
yline(0, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.2);

% Shade LHP (stable region)
patch([-max(abs(real(poles_cl)))*3, 0, 0, -max(abs(real(poles_cl)))*3], ...
      [-100 -100 100 100], C.growth, 'FaceAlpha', 0.06, 'EdgeColor','none');

% Plot poles (×) and zeros (○)
scatter(real(poles_cl), imag(poles_cl), 80, C.alert,  'x', 'LineWidth', 2.5, 'DisplayName', 'Poles');
if ~isempty(zeros_cl)
    scatter(real(zeros_cl), imag(zeros_cl), 80, C.light, 'o', 'LineWidth', 2.0, 'DisplayName', 'Zeros');
end

title('Closed-Loop Pole-Zero Map', 'FontSize', 11);
xlabel('Real Axis [σ]'); ylabel('Imaginary Axis [jω]');
stab_str = ternary_str2(la.stable, '✓ STABLE', '✗ UNSTABLE');
stab_col = ternary_col(la.stable, C.growth, C.alert);
text(0.05, 0.93, stab_str, 'Units','normalized', 'FontSize', 12, ...
    'FontWeight','bold','Color', stab_col);
text(0.05, 0.08, 'Shaded region = stable LHP', 'Units','normalized', ...
    'FontSize', 8, 'Color', C.growth);
lg9a = legend('FontSize',8); lg9a.Color=[0.1 0.12 0.16]; lg9a.TextColor=[0.9 0.92 0.95];

% Step response
ax9b = subplot(1, 2, 2);
hold on; grid on;
t_step_min = la.step_t / 60;
plot(t_step_min, la.step_y, 'Color', C.moisture, 'LineWidth', 2.5);
yline(1.0, '--', 'Setpoint', 'Color',[0.7 0.7 0.7], 'LineWidth', 1.2);
yline(0.9, ':',  '90%',     'Color', C.light,     'LineWidth', 1.0, 'FontSize', 8);
yline(0.1, ':',  '10%',     'Color', C.light,     'LineWidth', 1.0, 'FontSize', 8);
title('Closed-Loop Step Response (Temperature Setpoint)', 'FontSize', 11);
xlabel('Time [min]'); ylabel('Normalized Temperature Response');
text(0.60, 0.25, sprintf('Rise time:    %.1f min\nSettling:      %.1f min\nOvershoot:  %.1f%%', ...
    la.step_info.rise_time/60, la.step_info.settling_time/60, la.step_info.overshoot), ...
    'Units','normalized','FontSize',9,'Color',[0.85 0.9 0.85], ...
    'BackgroundColor',[0.12 0.15 0.20],'EdgeColor',[0.3 0.35 0.4],'Margin',5);

% ==========================================================================
%                        F I G U R E   10
%   Bode Plot – Open-Loop Frequency Response (Week 13)
% ==========================================================================
f10 = figure(10);
f10.Name = 'Fig 10: Bode Plot – Open-Loop';
f10.Position = [320 320 1200 650];
sgtitle('Bode Plot — Open-Loop Frequency Response L(jω) (Week 13)', ...
    'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

ax10a = subplot(2,1,1);
hold on; grid on;
semilogx(la.bode_w, la.bode_mag, 'Color', C.moisture, 'LineWidth', 2.2);
yline(0,   '--', '0 dB',  'Color',[0.7 0.7 0.7],'LineWidth',1.2,'FontSize',8);
yline(-6,  ':',  '-6 dB', 'Color',C.alert,'LineWidth',1.0,'FontSize',8);
if isfinite(la.gm) && la.wpc > 0
    xline(la.wpc, '--', sprintf('ω_{pc}=%.3f', la.wpc), 'Color',C.alert,'FontSize',8);
end
ylabel('Magnitude [dB]');
title(sprintf('Gain Margin = %.2f dB   |   Phase Margin = %.2f°', la.gm, la.pm), 'FontSize', 10);
set(ax10a, 'XScale','log');

ax10b = subplot(2,1,2);
hold on; grid on;
semilogx(la.bode_w, la.bode_phase, 'Color', C.humidity, 'LineWidth', 2.2);
yline(-180, '--', '−180°', 'Color',[0.7 0.7 0.7],'LineWidth',1.2,'FontSize',8);
if isfinite(la.pm) && la.wgc > 0
    xline(la.wgc, '--', sprintf('ω_{gc}=%.3f', la.wgc),'Color',C.light,'FontSize',8);
end
ylabel('Phase [degrees]'); xlabel('Frequency [rad/s]');
set(ax10b, 'XScale','log');

% ==========================================================================
%                        F I G U R E   11
%   Laplace ↔ Time-Domain Bridge (Week 13)
% ==========================================================================
f11 = figure(11);
f11.Name = 'Fig 11: Laplace-Time Domain Bridge';
f11.Position = [350 350 1200 560];
sgtitle('Laplace–Time Domain Connection: H(s)=1/(τs+1)  ↔  h(t)=(1/τ)e^{−t/τ}', ...
    'FontSize', 13, 'FontWeight', 'bold', 'Color', [0.9 0.95 1]);

ax11a = subplot(1,2,1);
hold on; grid on;
t_min = la.laplace_link.t_demo / 60;
plot(t_min, la.laplace_link.h_time * la.laplace_link.tau, ...
    'Color', C.humidity, 'LineWidth', 2.5);
xline(la.laplace_link.tau/60, '--', sprintf('t = τ = %.0f min', la.laplace_link.tau/60), ...
    'Color', C.alert, 'FontSize', 9);
title('Time Domain: h(t) = (1/τ)·e^{−t/τ}  [RC Filter]','FontSize',10);
xlabel('Time [min]'); ylabel('h(t) · τ [normalized]');
text(0.55, 0.7, sprintf('τ = %d s\n   = %.0f min', la.laplace_link.tau, la.laplace_link.tau/60), ...
    'Units','normalized','FontSize',10,'Color',[0.85 0.9 0.95]);

ax11b = subplot(1,2,2);
hold on; grid on;
w_cpd = la.laplace_link.w_demo * 86400 / (2*pi);
mask_w = w_cpd <= 10;
plot(w_cpd(mask_w), la.laplace_link.H_mag(mask_w),   'Color', C.co2,    'LineWidth',2.2,'DisplayName','|H(jω)|');
plot(w_cpd(mask_w), la.laplace_link.H_phase(mask_w)/90,'Color',C.alert,'LineWidth',1.8,'DisplayName','∠H(jω) / 90°');
xline(1/(2*pi*la.laplace_link.tau)*86400, '--', ...
    sprintf('f_c = 1/(2πτ)'), 'Color',[0.7 0.7 0.7],'FontSize',8);
title('Frequency Domain: H(jω) = 1/(jωτ+1)','FontSize',10);
xlabel('Frequency [cycles/day]'); ylabel('Normalized Magnitude / Phase');
set(ax11b,'XLim',[0 10]);
lg11b=legend('FontSize',8); lg11b.Color=[0.1 0.12 0.16]; lg11b.TextColor=[0.9 0.92 0.95];

% ==========================================================================
%                        F I G U R E   12
%   Smart Alert Dashboard
% ==========================================================================
f12 = figure(12);
f12.Name = 'Fig 12: Smart Alert Dashboard';
f12.Position = [380 380 1200 700];
set(f12, 'Color', [0.05 0.06 0.09]);

% Title banner
annotation('textbox', [0 0.88 1 0.12], ...
    'String', '🌿  SMART GREENHOUSE — Intelligent Alert Dashboard', ...
    'FontSize', 16, 'FontWeight', 'bold', ...
    'Color', [0.4 0.95 0.6], 'EdgeColor', 'none', ...
    'HorizontalAlignment', 'center', 'BackgroundColor', [0.07 0.10 0.14]);

% Alert panel
n_alerts = length(ms.alerts);
alert_colors_map = {[1 0.7 0.2], [1 0.4 0.4], [0.4 0.95 0.6], [0.4 0.8 1]};
for i = 1:n_alerts
    y_pos = 0.85 - i * (0.78/n_alerts);
    col   = alert_colors_map{mod(i-1,4)+1};
    annotation('textbox', [0.04 y_pos 0.92 0.10], ...
        'String', ms.alerts{i}, ...
        'FontSize', 11, 'Color', col, ...
        'BackgroundColor', [0.10 0.13 0.18], 'EdgeColor', col, ...
        'LineWidth', 1.5, 'Margin', 8);
end

% Status gauges (text-based)
gauge_y = 0.04;
metrics = {
    sprintf('🌡  Avg Temp:      %.1f°C',  mean(ms.denoised.temperature)), ...
    sprintf('💧  Avg Moisture:  %.1f%%',   mean(ms.denoised.soil_moisture)), ...
    sprintf('🌫  Avg CO₂:       %.0f ppm', mean(ms.denoised.co2)), ...
    sprintf('🌱  Growth Score:  %.1f/100', mean(ms.growth_index))
};
for m = 1:4
    annotation('textbox', [0.02 + (m-1)*0.245 gauge_y 0.23 0.09], ...
        'String', metrics{m}, 'FontSize', 9.5, ...
        'Color', [0.85 0.9 0.85], 'BackgroundColor', [0.08 0.11 0.16], ...
        'EdgeColor', [0.25 0.35 0.30], 'LineWidth', 1.2, 'Margin', 6);
end

fprintf('\n✅ All 12 figures generated successfully.\n');
fprintf('   → Run SmartGreenhouseApp.mlapp for the interactive dashboard.\n\n');

% ── Helper functions (local) ─────────────────────────────────────────────
function annotation_box(ax, txt)
    text(0.02, 0.97, txt, 'Parent', ax, 'Units', 'normalized', ...
        'VerticalAlignment','top','FontSize',7.5, ...
        'Color',[0.75 0.85 0.75], 'BackgroundColor',[0.10 0.13 0.18], ...
        'EdgeColor',[0.25 0.35 0.25],'Margin',4);
end

function s = ternary_str2(cond, s1, s2)
    if cond; s = s1; else; s = s2; end
end

function c = ternary_col(cond, c1, c2)
    if cond; c = c1; else; c = c2; end
end
