function results = lti_operations(signals)
% ==========================================================================
% LTI_OPERATIONS  -  Time-Domain LTI System Analysis (Weeks 1–4)
% ==========================================================================
% PURPOSE:
%   Demonstrates core LTI system concepts applied to greenhouse sensor data:
%     1. Impulse Response  - RC low-pass filter impulse response h(t)
%     2. Convolution       - Filter each sensor signal via conv(x, h)
%     3. Time Shifting     - Delay a signal by a fixed number of samples
%     4. Amplitude Scaling - Demonstrate linearity via scalar multiplication
%     5. Superposition     - Show that T{ax+by} = aT{x} + bT{y}
%
% INPUT:
%   signals  - Struct from generate_signals()
%
% OUTPUT:
%   results  - Struct containing:
%              .h            Impulse response vector
%              .t_h          Time axis for h [s]
%              .filtered     Struct: convolved versions of each sensor signal
%              .shifted      Struct: time-shifted soil moisture signal
%              .scaled       Struct: scaled versions for superposition demo
%              .superpos_lhs Left-hand side of superposition test
%              .superpos_rhs Right-hand side of superposition test
%
% LTI THEORY NOTES:
%   An LTI system is completely characterized by its impulse response h(t).
%   Any input x(t) produces output:  y(t) = x(t) * h(t)  (convolution)
%   where '*' denotes linear convolution.
%
%   RC Low-Pass Filter (continuous-time):
%     H(s) = 1/(τs + 1)   →   h(t) = (1/τ) * exp(-t/τ) * u(t)
%   This smooths rapidly varying signals (removes high-frequency noise).
%
%   This same filter is used in Week 13 as a Laplace domain example.
% ==========================================================================

    t   = signals.t;
    Fs  = 1 / (t(2) - t(1));           % Sampling frequency [Hz]
    N   = length(t);

    % ======================================================================
    % SECTION 1: IMPULSE RESPONSE  h(t) = (1/τ) * exp(-t/τ)
    % ======================================================================
    % We model a first-order RC low-pass filter used for temperature smoothing.
    % Time constant τ = 10 minutes (600 s) — typical greenhouse thermal lag.

    tau    = 600;                        % Time constant [seconds]
    t_h    = 0 : (1/Fs) : 10*tau;       % Span 10τ to capture full response
    h      = (1/tau) * exp(-t_h / tau); % Continuous-time impulse response h(t)
    h      = h / sum(h) * Fs;           % Normalize for discrete convolution

    results.h   = h;
    results.t_h = t_h;
    results.tau = tau;

    % ======================================================================
    % SECTION 2: CONVOLUTION  y(t) = x(t) * h(t)
    % ======================================================================
    % Apply the RC filter to all 5 sensor signals via discrete convolution.
    % MATLAB conv() performs linear convolution; we use 'same' to keep length.
    % The output y is smoother (high-frequency noise attenuated).

    fields = signals.meta.fields;
    filtered = struct();

    for k = 1:length(fields)
        x_raw          = signals.(fields{k});           % Original noisy signal
        y_conv         = conv(x_raw, h, 'same') / Fs;  % Linear convolution (normalized)
        filtered.(fields{k}) = y_conv;
    end

    results.filtered = filtered;
    results.Fs       = Fs;

    % ======================================================================
    % SECTION 3: TIME SHIFTING  x_shifted(t) = x(t - t0)
    % ======================================================================
    % Demonstrates that time-shifting a signal by t0 seconds corresponds to a
    % circular (cyclic) or linear shift in the discrete domain.
    %
    % APPLICATION: Simulate a 2-hour sensor measurement delay (e.g., data
    % logger stores moisture readings with a communication lag).

    shift_hours = 2;                      % Shift amount [hours]
    shift_samp  = round(shift_hours * 3600 * Fs);   % Samples to shift

    x_orig   = signals.soil_moisture;
    x_shifted = [zeros(1, shift_samp), x_orig(1:end-shift_samp)];  % Right shift

    results.shifted.original  = x_orig;
    results.shifted.shifted   = x_shifted;
    results.shifted.delay_s   = shift_hours * 3600;
    results.shifted.delay_hrs = shift_hours;

    % ======================================================================
    % SECTION 4: AMPLITUDE SCALING  y = a * x(t)
    % ======================================================================
    % Demonstrates linearity: scaling the input scales the output by the
    % same factor. APPLICATION: Simulating different soil types (clay holds
    % more moisture than sandy soil → same sensor, different gain).

    a1 = 1.0;     % Sandy soil (reference)
    a2 = 0.7;     % Loamy soil (retains less surface moisture)
    a3 = 1.3;     % Clay soil  (retains more moisture)

    x_ref    = signals.soil_moisture - mean(signals.soil_moisture); % Zero-mean
    results.scaled.a_values  = [a1, a2, a3];
    results.scaled.labels    = {'Sandy (×1.0)', 'Loamy (×0.7)', 'Clay (×1.3)'};
    results.scaled.signals   = {a1*x_ref, a2*x_ref, a3*x_ref};
    results.scaled.mean_val  = mean(signals.soil_moisture);

    % ======================================================================
    % SECTION 5: SUPERPOSITION PRINCIPLE  T{ax + by} = aT{x} + bT{y}
    % ======================================================================
    % Verify LTI superposition for the RC filter applied to temperature + CO2.
    % (Physical meaning: combined environmental signal filtered = sum of
    %  individually filtered component signals.)

    a  = 0.5;
    b  = 0.002;   % Scale factor for CO2 (units: ppm → °C equivalent)

    x1 = signals.temperature;
    x2 = signals.co2;

    % LHS: filter the combined (weighted sum) signal
    combined_input = a * x1 + b * x2;
    lhs = conv(combined_input, h, 'same') / Fs;

    % RHS: filter each signal separately, then combine
    y1  = conv(x1, h, 'same') / Fs;
    y2  = conv(x2, h, 'same') / Fs;
    rhs = a * y1 + b * y2;

    results.superpos.lhs      = lhs;
    results.superpos.rhs      = rhs;
    results.superpos.error    = max(abs(lhs - rhs));   % Should be ~0 (floating point)
    results.superpos.a        = a;
    results.superpos.b        = b;

    fprintf('\n=== LTI Superposition Verification ===\n');
    fprintf('  Max |LHS - RHS| = %.2e  (ideal: 0)\n', results.superpos.error);
    if results.superpos.error < 1e-6
        fprintf('  ✓ Superposition VERIFIED — system is LTI\n');
    else
        fprintf('  ✗ Superposition check failed — review signal construction\n');
    end

end
