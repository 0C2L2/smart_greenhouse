function ms = mixed_signals(signals, lti_results, fa_results)
% ==========================================================================
% MIXED_SIGNALS  -  Multi-Sensor Fusion & Smart Decision Engine (Weeks 10–12)
% ==========================================================================
% PURPOSE:
%   Combines all five sensor signals into a unified "greenhouse state"
%   representation, applies Fourier-based filtering/denoising, and
%   implements a smart decision engine that triggers real-world actions
%   based on signal analysis.
%
% TOPICS COVERED:
%   Week 10: Mixed signal classes (periodic + aperiodic + noise)
%   Week 11: Fourier-based filtering and feature extraction
%   Week 12: Decision-making from processed signal features
%
% INPUTS:
%   signals     - Raw sensor signals struct (from generate_signals)
%   lti_results - LTI processing results (from lti_operations)
%   fa_results  - Fourier analysis results (from fourier_analysis)
%
% OUTPUT:
%   ms  - Struct containing:
%         .composite       Normalized composite greenhouse index [0–100]
%         .denoised        Struct: denoised versions of each signal
%         .alerts          Cell array of triggered smart alerts
%         .alert_times     Time indices where alerts fire
%         .growth_index    Normalized plant growth favorability [0–100]
%         .decisions       Struct: irrigation/ventilation/heating actions
%
% SMART DECISION LOGIC:
%   ┌─────────────────────────────────────────────────────────────┐
%   │ Rule 1: DROUGHT ALERT                                       │
%   │   Condition: soil_moisture < 45% AND temperature > 28°C    │
%   │   Action:    Trigger irrigation + alert notification        │
%   │                                                             │
%   │ Rule 2: HIGH CO2 ALERT                                      │
%   │   Condition: co2 > 600 ppm (filtered)                      │
%   │   Action:    Open ventilation windows                       │
%   │                                                             │
%   │ Rule 3: HUMIDITY MOLD RISK                                  │
%   │   Condition: humidity > 85%RH AND temperature > 20°C       │
%   │   Action:    Reduce misting, increase airflow               │
%   │                                                             │
%   │ Rule 4: LOW LIGHT GROWTH ALERT                              │
%   │   Condition: light < 2000 lux (daytime, 7AM–6PM)           │
%   │   Action:    Activate supplemental grow lights              │
%   └─────────────────────────────────────────────────────────────┘
% ==========================================================================

    t      = signals.t;
    t_hrs  = t / 3600;          % Time in hours for readability
    N      = length(t);
    Fs     = lti_results.Fs;

    % ======================================================================
    % SECTION 1: SIGNAL DENOISING  (Fourier-based + LTI filtering)
    % ======================================================================
    % Strategy: Use the LTI low-pass filter outputs from lti_operations as
    % our denoised signals. Additionally apply frequency-domain zeroing to
    % remove noise floor above the dominant signal band.
    % ======================================================================

    fields = signals.meta.fields;
    names  = signals.meta.names;
    units  = signals.meta.units;
    denoised = struct();

    for k = 1:length(fields)
        fname  = fields{k};
        x_raw  = signals.(fname);

        % Frequency-domain denoising: zero bins above cutoff frequency
        % Cutoff = 5 cycles/day (anything faster = noise in greenhouse context)
        cutoff_cpd = 5;
        cutoff_hz  = cutoff_cpd / 86400;
        cutoff_bin = round(cutoff_hz / (Fs/N)) + 1;
        cutoff_bin = min(cutoff_bin, floor(N/2));

        X       = fft(x_raw);
        X_clean = X;
        X_clean(cutoff_bin+1 : N-cutoff_bin+1) = 0;    % Zero high-freq bins
        x_denoised = real(ifft(X_clean));               % Back to time domain

        denoised.(fname) = x_denoised;

        % Compute SNR improvement
        noise_raw      = x_raw - x_denoised;
        snr_orig       = 10*log10(var(x_denoised) / max(var(x_raw - x_denoised), eps));
        denoised.([fname '_snr']) = snr_orig;
    end

    ms.denoised = denoised;

    % ======================================================================
    % SECTION 2: COMPOSITE GREENHOUSE INDEX
    % ======================================================================
    % Combines all sensor signals into a single normalized health index.
    % Each signal is normalized to [0,1] and weighted by agronomic importance:
    %   Soil Moisture : 30% weight  (most critical for plant health)
    %   Temperature   : 25% weight
    %   Humidity      : 20% weight
    %   CO2           : 15% weight  (inverted: high CO2 = lower index)
    %   Light         : 10% weight
    % ======================================================================

    weights = [0.30, 0.25, 0.20, 0.15, 0.10];

    % Normalize each denoised signal to [0, 1]
    normed = zeros(length(fields), N);
    for k = 1:length(fields)
        sig_k = denoised.(fields{k});
        sig_min = min(sig_k);
        sig_max = max(sig_k);
        if sig_max > sig_min
            normed(k,:) = (sig_k - sig_min) / (sig_max - sig_min);
        else
            normed(k,:) = 0.5 * ones(1, N);
        end
    end

    % Invert CO2 index (higher CO2 → lower greenhouse health score)
    normed(4,:) = 1 - normed(4,:);

    % Weighted sum → composite index [0,100]
    composite = 100 * (weights * normed);
    ms.composite       = composite;
    ms.composite_mean  = mean(composite);

    % ======================================================================
    % SECTION 3: PLANT GROWTH FAVORABILITY INDEX
    % ======================================================================
    % Based on agronomic optima for common greenhouse crops (e.g., tomatoes):
    %   Soil Moisture: optimal 55–75%      → quadratic penalty outside range
    %   Temperature:   optimal 20–26°C     → quadratic penalty
    %   CO2:           optimal 400–700 ppm → linear benefit
    %   Light:         optimal > 10000 lux (daytime) → saturating function
    % ======================================================================

    % Soil moisture score (Gaussian-shaped, peak at 65%)
    sm_score = exp(-((denoised.soil_moisture - 65).^2) / (2*10^2));

    % Temperature score (peak at 23°C, half-width 4°C)
    temp_score = exp(-((denoised.temperature - 23).^2) / (2*4^2));

    % CO2 score: linear from 400 (=0.5 score) to 700 ppm (=1.0 score)
    co2_score = max(0, min(1, (denoised.co2 - 400) / 300));

    % Light score: saturating sigmoid above 5000 lux
    light_score = 1 ./ (1 + exp(-(denoised.light - 10000)/3000));

    % Combined growth index [0–100]
    growth_index = 100 * (0.35*sm_score + 0.30*temp_score + ...
                          0.20*light_score + 0.15*co2_score);
    ms.growth_index = growth_index;

    % ======================================================================
    % SECTION 4: SMART DECISION ENGINE
    % ======================================================================

    alerts      = {};
    alert_times = {};
    decisions   = struct();

    % --- Rule 1: DROUGHT ALERT ---
    drought_mask = (denoised.soil_moisture < 45) & (denoised.temperature > 28);
    if any(drought_mask)
        alert_hrs = t_hrs(drought_mask);
        alerts{end+1} = sprintf('🚨 DROUGHT ALERT: Low moisture (<45%%) + High temp (>28°C) detected at %.1f h', alert_hrs(1));
        alert_times{end+1} = alert_hrs;
        decisions.irrigate = true;
        decisions.irrigate_start_h = alert_hrs(1);
    else
        decisions.irrigate = false;
    end

    % --- Rule 2: HIGH CO2 ALERT ---
    co2_thresh = 600;
    co2_high_mask = denoised.co2 > co2_thresh;
    if any(co2_high_mask)
        co2_alert_hrs = t_hrs(co2_high_mask);
        pct_time = 100 * sum(co2_high_mask) / N;
        alerts{end+1} = sprintf('⚠️  HIGH CO₂ ALERT: CO₂ > %d ppm for %.1f%% of day. Ventilation recommended.', co2_thresh, pct_time);
        alert_times{end+1} = co2_alert_hrs;
        decisions.ventilate = true;
    else
        decisions.ventilate = false;
    end

    % --- Rule 3: MOLD RISK (High Humidity + Warm Temperature) ---
    mold_mask = (denoised.humidity > 85) & (denoised.temperature > 20);
    if any(mold_mask)
        mold_hrs = t_hrs(mold_mask);
        alerts{end+1} = sprintf('🍄 MOLD RISK: Humidity > 85%%%% with temp > 20°C at %.1f h. Reduce misting.', mold_hrs(1));
        alert_times{end+1} = mold_hrs;
        decisions.reduce_misting = true;
    else
        decisions.reduce_misting = false;
    end

    % --- Rule 4: LOW LIGHT DURING DAYTIME ---
    daytime_mask = (t >= 7*3600) & (t <= 18*3600);
    low_light_mask = (denoised.light < 2000) & daytime_mask;
    if any(low_light_mask)
        light_hrs = t_hrs(low_light_mask);
        pct_low = 100 * sum(low_light_mask) / sum(daytime_mask);
        alerts{end+1} = sprintf('💡 LOW LIGHT ALERT: Light < 2000 lux for %.1f%% of daytime. Grow lights activated.', pct_low);
        alert_times{end+1} = light_hrs;
        decisions.grow_lights = true;
    else
        decisions.grow_lights = false;
    end

    % If no alerts, add healthy status
    if isempty(alerts)
        alerts{1} = '✅ GREENHOUSE STATUS: All parameters within optimal range.';
    end

    ms.alerts      = alerts;
    ms.alert_times = alert_times;
    ms.decisions   = decisions;
    ms.t_hrs       = t_hrs;

    % ======================================================================
    % SECTION 5: FREQUENCY-DOMAIN EVIDENCE FOR DECISIONS
    % ======================================================================
    % Extract dominant cycle periods from each denoised signal to verify
    % the physical meaning of the decisions.
    % ======================================================================

    % Correlate soil moisture with temperature (negative correlation expected)
    [xcorr_vals, xcorr_lags] = xcorr(denoised.soil_moisture - mean(denoised.soil_moisture), ...
                                     denoised.temperature    - mean(denoised.temperature), ...
                                     'normalized');
    lag_samples = xcorr_lags;
    lag_seconds = lag_samples / Fs;

    [~, max_idx] = max(abs(xcorr_vals));
    ms.xcorr.values    = xcorr_vals;
    ms.xcorr.lags_s    = lag_seconds;
    ms.xcorr.peak_lag_h = lag_seconds(max_idx) / 3600;

    fprintf('\n=== Smart Greenhouse Decision Report ===\n');
    for i = 1:length(alerts)
        fprintf('  %s\n', alerts{i});
    end
    fprintf('  Peak moisture-temp anti-correlation lag: %.1f hours\n', ms.xcorr.peak_lag_h);
    fprintf('  Mean Growth Favorability Index: %.1f / 100\n', mean(growth_index));

end
