function la = laplace_analysis(signals)
% ==========================================================================
% LAPLACE_ANALYSIS  -  Laplace Transform & Control System Analysis (Week 13)
% ==========================================================================
% PURPOSE:
%   Models the greenhouse heating/cooling control loop in the Laplace domain
%   and analyzes stability, transient response, and frequency characteristics.
%
%   SYSTEM MODELED:  Greenhouse Temperature Control Loop
%   ┌─────────────────────────────────────────────────────────────────────┐
%   │                                                                     │
%   │   Setpoint ──►[+]──► Controller ──► Heater ──► Greenhouse ──►T(t) │
%   │               [-]                                          │         │
%   │                └──────────────── Sensor ◄──────────────────┘         │
%   │                                                                     │
%   └─────────────────────────────────────────────────────────────────────┘
%
%   Transfer Functions:
%     Plant (Greenhouse thermal):  G(s) = Kp / (τp*s + 1)
%       Kp = 2.0 [°C/W], τp = 900 s (15 min thermal time constant)
%
%     Controller (PI):             C(s) = Kc*(1 + 1/(Ti*s)) = Kc*(Ti*s+1)/(Ti*s)
%       Kc = 3.0, Ti = 600 s
%
%     Sensor:                      H(s) = 1/(τs*s + 1)
%       τs = 30 s (fast temperature sensor)
%
%   Open-loop:    L(s) = C(s)*G(s)*H(s)
%   Closed-loop:  T_cl(s) = L(s) / (1 + L(s))
%
% OUTPUT:
%   la  - Struct containing:
%         .sys_plant    Transfer function object for plant G(s)
%         .sys_ctrl     Transfer function object for controller C(s)
%         .sys_sensor   Transfer function object for sensor H(s)
%         .sys_ol       Open-loop L(s)
%         .sys_cl       Closed-loop T_cl(s)
%         .poles        Closed-loop poles
%         .zeros        Closed-loop zeros
%         .stable       Boolean: is closed-loop stable?
%         .step_t       Step response time vector
%         .step_y       Step response output
%         .bode_w       Bode plot frequencies [rad/s]
%         .bode_mag     Magnitude [dB]
%         .bode_phase   Phase [degrees]
%         .gm           Gain margin [dB]
%         .pm           Phase margin [degrees]
%
% STABILITY ANALYSIS THEORY (Week 13):
%   A system is BIBO stable if ALL closed-loop poles have negative real parts
%   (i.e., lie in the left-half s-plane).
%   Gain margin (GM): how much gain can increase before instability.
%   Phase margin (PM): how much phase lag can increase before instability.
%   Design targets: GM > 6 dB, PM > 30° for robust control.
% ==========================================================================

    % ======================================================================
    % SECTION 1: DEFINE TRANSFER FUNCTIONS
    % ======================================================================

    % Plant: Greenhouse thermal dynamics  G(s) = Kp/(τp*s + 1)
    Kp = 2.0;      % Plant gain [°C/W]
    tau_p = 900;   % Thermal time constant [s] (15 minutes)
    G_num = Kp;
    G_den = [tau_p, 1];          % τp*s + 1
    sys_plant = tf(G_num, G_den);

    % PI Controller  C(s) = Kc*(Ti*s + 1)/(Ti*s)
    Kc = 3.0;      % Controller gain
    Ti = 600;      % Integral time [s]
    C_num = Kc * [Ti, 1];        % Kc*(Ti*s + 1)
    C_den = [Ti, 0];             % Ti*s
    sys_ctrl = tf(C_num, C_den);

    % Sensor: Temperature sensor dynamics  H(s) = 1/(τs*s + 1)
    tau_s = 30;    % Sensor time constant [s]
    H_num = 1;
    H_den = [tau_s, 1];
    sys_sensor = tf(H_num, H_den);

    la.sys_plant  = sys_plant;
    la.sys_ctrl   = sys_ctrl;
    la.sys_sensor = sys_sensor;

    % ======================================================================
    % SECTION 2: OPEN-LOOP AND CLOSED-LOOP TRANSFER FUNCTIONS
    % ======================================================================

    % Open-loop:  L(s) = C(s)*G(s)*H(s)
    sys_ol = series(series(sys_ctrl, sys_plant), sys_sensor);

    % Closed-loop (unity negative feedback on open-loop):
    sys_cl = feedback(sys_ol, 1);

    la.sys_ol = sys_ol;
    la.sys_cl = sys_cl;

    % ======================================================================
    % SECTION 3: POLE-ZERO ANALYSIS
    % ======================================================================

    cl_poles = pole(sys_cl);
    cl_zeros = zero(sys_cl);

    la.poles = cl_poles;
    la.zeros = cl_zeros;

    % Stability check: all poles must have Re(p) < 0
    la.stable = all(real(cl_poles) < 0);

    fprintf('\n=== Laplace / Control System Analysis ===\n');
    fprintf('Closed-Loop Poles:\n');
    for i = 1:length(cl_poles)
        re = real(cl_poles(i));
        im = imag(cl_poles(i));
        if im == 0
            fprintf('  p%d = %.4f  (real)\n', i, re);
        else
            fprintf('  p%d = %.4f + %.4fj\n', i, re, im);
        end
    end
    fprintf('System is %s\n', ternary_str(la.stable, 'STABLE ✓', 'UNSTABLE ✗'));

    % ======================================================================
    % SECTION 4: STEP RESPONSE
    % ======================================================================
    % Compute the closed-loop step response — represents how the temperature
    % tracks a setpoint change (e.g., from 20°C to 22°C in winter).

    t_step = linspace(0, 5*tau_p, 1000);    % Simulate for 5 time constants
    [step_y, step_t] = step(sys_cl, t_step);

    la.step_t = step_t;
    la.step_y = step_y;

    % Step response characteristics
    info = stepinfo(sys_cl);
    la.step_info.rise_time    = info.RiseTime;
    la.step_info.settling_time = info.SettlingTime;
    la.step_info.overshoot    = info.Overshoot;
    la.step_info.peak         = info.Peak;

    fprintf('\nStep Response Characteristics:\n');
    fprintf('  Rise Time:     %.1f s (%.1f min)\n', info.RiseTime,    info.RiseTime/60);
    fprintf('  Settling Time: %.1f s (%.1f min)\n', info.SettlingTime, info.SettlingTime/60);
    fprintf('  Overshoot:     %.2f %%\n', info.Overshoot);

    % ======================================================================
    % SECTION 5: BODE PLOT DATA
    % ======================================================================
    % Generate Bode plot frequency response for the open-loop system L(s).
    % This reveals gain and phase margins for stability assessment.

    w = logspace(-4, 1, 500);      % Frequency range [rad/s]
    [mag, phase, w_out] = bode(sys_ol, w);
    mag_db    = 20*log10(squeeze(mag));
    phase_deg = squeeze(phase);

    la.bode_w     = w_out;
    la.bode_mag   = mag_db;
    la.bode_phase = phase_deg;

    % Gain and phase margins
    try
        [gm, pm, wgc, wpc] = margin(sys_ol);
        la.gm  = 20*log10(gm);     % Convert to dB
        la.pm  = pm;
        la.wgc = wgc;              % Gain crossover frequency [rad/s]
        la.wpc = wpc;              % Phase crossover frequency [rad/s]
        fprintf('\nFrequency-Domain Margins:\n');
        fprintf('  Gain Margin:   %.2f dB  (target > 6 dB) %s\n',  la.gm, ternary_str(la.gm>6,'✓','✗'));
        fprintf('  Phase Margin:  %.2f deg (target > 30°)  %s\n',  la.pm, ternary_str(la.pm>30,'✓','✗'));
    catch
        la.gm = Inf;
        la.pm = Inf;
        fprintf('\n  Margins: Could not compute (system may be stable with infinite margins)\n');
    end

    % ======================================================================
    % SECTION 6: LAPLACE TRANSFORM CONNECTION TO SENSOR SIGNALS
    % ======================================================================
    % Show that the LTI impulse response h(t)=(1/τ)e^(-t/τ) from Weeks 1-4
    % corresponds exactly to the Laplace transfer function H(s)=1/(τs+1).
    % Verify the relationship numerically.

    tau_demo   = 600;                          % Same τ as in lti_operations.m
    Fs_demo    = 0.1;                          % 0.1 Hz sampling (10s per sample)
    t_demo     = 0 : (1/Fs_demo) : 10*tau_demo;
    h_time     = (1/tau_demo) * exp(-t_demo / tau_demo);   % h(t) from Week 1-4

    % Theoretical H(jω) = 1/(jωτ+1), compute magnitude
    w_demo     = 2*pi * linspace(0, Fs_demo/2, 512);
    H_laplace  = 1 ./ (1j * w_demo * tau_demo + 1);

    la.laplace_link.h_time    = h_time;
    la.laplace_link.t_demo    = t_demo;
    la.laplace_link.w_demo    = w_demo;
    la.laplace_link.H_mag     = abs(H_laplace);
    la.laplace_link.H_phase   = angle(H_laplace) * 180/pi;
    la.laplace_link.tau       = tau_demo;

    fprintf('\n✓ Laplace analysis complete.\n');
end

% Helper: ternary string selector
function s = ternary_str(cond, s_true, s_false)
    if cond
        s = s_true;
    else
        s = s_false;
    end
end
