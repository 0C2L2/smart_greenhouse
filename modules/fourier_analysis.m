function fa = fourier_analysis(signals, lti_results)
% ==========================================================================
% FOURIER_ANALYSIS  -  Frequency-Domain Analysis Module (Weeks 6–9)
% ==========================================================================
% PURPOSE:
%   Applies Discrete Fourier Transform (DFT via FFT algorithm) to all five
%   greenhouse sensor signals. This module covers:
%     1. Single-sided amplitude spectrum of each sensor signal
%     2. Identification of dominant frequency components (daily cycles, harmonics)
%     3. Spectral comparison: raw (noisy) vs. LTI-filtered signal
%     4. FIR bandpass filter design and application (Fourier-based filtering)
%     5. Power Spectral Density (PSD) estimation using Welch's method
%
% INPUTS:
%   signals     - Struct from generate_signals()
%   lti_results - Struct from lti_operations() (for filtered signals)
%
% OUTPUT:
%   fa  - Struct containing:
%         .f          frequency axis [Hz]
%         .f_hours    frequency axis [cycles/day] (intuitive for greenhouse)
%         .spectra    struct: single-sided |X(f)| for each sensor (raw)
%         .spectra_filt struct: spectra of filtered signals
%         .dominant   struct: top dominant frequencies per sensor
%         .bandpass   struct: FIR bandpass filter info + filtered signals
%         .psd        struct: Welch PSD for soil moisture
%
% THEORY NOTES (Weeks 6-9):
%   The DFT of a length-N sequence x[n] sampled at Fs:
%       X[k] = Σ x[n] * exp(-j*2π*k*n/N),  k = 0,...,N-1
%   Frequency resolution:  Δf = Fs / N  [Hz]
%   One-sided spectrum (positive frequencies only) for real signals.
%
%   Greenhouse signals have strong components at:
%       f₁ = 1/86400 Hz ≈ 11.57 µHz  (once-per-day, diurnal cycle)
%       f₂ = 2/86400 Hz              (twice-per-day, 2nd harmonic)
%   These appear as sharp peaks in the magnitude spectrum.
% ==========================================================================

    t  = signals.t;
    Fs = 1 / (t(2) - t(1));        % Sampling frequency [Hz]
    N  = length(t);
    dt = t(2) - t(1);

    % Frequency axis (positive frequencies only, one-sided)
    f      = (0 : N/2) * (Fs / N);     % [Hz]
    f_cpd  = f * 86400;                 % [cycles per day] – more intuitive

    fa.f       = f;
    fa.f_cpd   = f_cpd;                 % cycles per day
    fa.Fs      = Fs;
    fa.N       = N;

    fields = signals.meta.fields;
    names  = signals.meta.names;

    % ======================================================================
    % SECTION 1: FFT MAGNITUDE SPECTRA (raw and filtered)
    % ======================================================================
    % For each sensor, compute the one-sided magnitude spectrum.
    % We apply a Hanning window to reduce spectral leakage.
    % ======================================================================

    win = hanning(N)';          % Hanning window (row vector)
    win_gain = sum(win);        % Coherent gain for amplitude correction

    spectra      = struct();
    spectra_filt = struct();
    dominant     = struct();

    for k = 1:length(fields)
        fname = fields{k};

        % ---------- Raw signal spectrum ----------
        x_raw    = signals.(fname);
        X_raw    = fft(x_raw .* win) / win_gain;       % Windowed FFT, normalized
        X_mag    = (2/N) * abs(X_raw(1:N/2+1));        % One-sided amplitude spectrum
        X_mag(1) = X_mag(1) / 2;                        % DC term not doubled

        spectra.(fname) = X_mag;

        % ---------- Filtered signal spectrum ----------
        x_filt   = lti_results.filtered.(fname);
        X_filt   = fft(x_filt .* win) / win_gain;
        X_filt_m = (2/N) * abs(X_filt(1:N/2+1));
        X_filt_m(1) = X_filt_m(1) / 2;

        spectra_filt.(fname) = X_filt_m;

        % ---------- Dominant frequency identification ----------
        % Find the top 5 peaks (excluding DC) in the spectrum
        X_no_dc   = X_mag;
        X_no_dc(1) = 0;                                  % Remove DC

        % Use findpeaks if Signal Processing Toolbox is available
        try
            [pks, locs] = findpeaks(X_no_dc, 'SortStr', 'descend', 'NPeaks', 5);
            dom_f_hz  = f(locs);
            dom_f_cpd = dom_f_hz * 86400;
            dom_amp   = pks;
        catch
            % Fallback: simple sort-based peak finding
            [sorted_amp, sorted_idx] = sort(X_no_dc, 'descend');
            top5 = sorted_idx(1:min(5, end));
            dom_f_hz  = f(top5);
            dom_f_cpd = dom_f_hz * 86400;
            dom_amp   = X_no_dc(top5);
        end

        dominant.(fname).f_hz  = dom_f_hz;
        dominant.(fname).f_cpd = dom_f_cpd;
        dominant.(fname).amp   = dom_amp;

        % Print summary
        fprintf('\n[%s] Top dominant frequencies:\n', names{k});
        for p = 1:length(dom_f_hz)
            if dom_f_hz(p) > 0
                period_h = 1 / (dom_f_hz(p) * 3600);    % Period in hours
                fprintf('  f=%.4f cpd | T≈%.1f h | Amp=%.3f %s\n', ...
                    dom_f_cpd(p), period_h, dom_amp(p), signals.meta.units{k});
            end
        end
    end

    fa.spectra      = spectra;
    fa.spectra_filt = spectra_filt;
    fa.dominant     = dominant;

    % ======================================================================
    % SECTION 2: FIR BANDPASS FILTER — CO2 Climate Cycle Extraction
    % ======================================================================
    % GOAL: Extract the dominant diurnal (once-per-day) CO2 fluctuation by
    %       designing an FIR bandpass filter using the window method.
    %
    % Passband:  0.5–2.0 cycles/day  (isolate diurnal + 2nd harmonic)
    % The filter is designed via the window method (Hamming window).
    % ======================================================================

    % Convert cutoffs from cycles/day → normalized frequency (0 to 1, where 1=Fs/2)
    f_low_cpd  = 0.5;                          % Lower cutoff [cycles/day]
    f_high_cpd = 2.5;                          % Upper cutoff [cycles/day]
    f_low_hz   = f_low_cpd  / 86400;           % [Hz]
    f_high_hz  = f_high_cpd / 86400;           % [Hz]
    Wn         = [f_low_hz, f_high_hz] / (Fs/2);   % Normalized [0,1]
    Wn         = min(max(Wn, 0.0001), 0.9999); % Safety clamp

    fir_order  = 256;                           % FIR filter order

    % Design FIR bandpass filter
    try
        b_fir = fir1(fir_order, Wn, 'bandpass', hamming(fir_order+1));
    catch
        % Fallback: rectangular window
        b_fir = fir1(fir_order, Wn, 'bandpass');
    end

    % Apply to CO2 signal
    co2_raw      = signals.co2;
    co2_bandpass = filtfilt(b_fir, 1, co2_raw);   % Zero-phase filtering

    % Apply to soil moisture for irrigation cycle extraction
    moist_raw      = signals.soil_moisture;
    moist_bandpass = filtfilt(b_fir, 1, moist_raw);

    fa.bandpass.b_fir          = b_fir;
    fa.bandpass.f_low_cpd      = f_low_cpd;
    fa.bandpass.f_high_cpd     = f_high_cpd;
    fa.bandpass.co2_raw        = co2_raw;
    fa.bandpass.co2_filtered   = co2_bandpass;
    fa.bandpass.moist_raw      = moist_raw;
    fa.bandpass.moist_filtered = moist_bandpass;

    % Spectrum of bandpass output (CO2)
    X_bp    = fft(co2_bandpass .* win) / win_gain;
    X_bp_m  = (2/N) * abs(X_bp(1:N/2+1));
    X_bp_m(1) = X_bp_m(1)/2;
    fa.bandpass.co2_spectrum = X_bp_m;

    % ======================================================================
    % SECTION 3: POWER SPECTRAL DENSITY — Welch Method (Soil Moisture)
    % ======================================================================
    % Welch's method averages periodograms of overlapping segments to reduce
    % variance in the PSD estimate. Better for noisy, non-stationary signals.
    % ======================================================================

    seg_len  = min(1024, floor(N/4));   % Segment length (power of 2 preferred)
    n_overlap = floor(seg_len / 2);     % 50% overlap

    try
        [pxx, f_psd] = pwelch(signals.soil_moisture, ...
                               hanning(seg_len), n_overlap, seg_len, Fs);
        fa.psd.pxx    = 10*log10(pxx + eps);   % Convert to dB
        fa.psd.f      = f_psd;
        fa.psd.f_cpd  = f_psd * 86400;
    catch
        % Fallback: simple periodogram
        X_psd      = fft(signals.soil_moisture) / N;
        fa.psd.pxx = 10*log10(abs(X_psd(1:N/2+1)).^2 + eps);
        fa.psd.f   = f;
        fa.psd.f_cpd = f_cpd;
    end

    fprintf('\n✓ Fourier analysis complete for all %d sensor signals.\n', length(fields));
end
