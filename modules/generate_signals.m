function signals = generate_signals(t, scenario)
% ==========================================================================
% GENERATE_SIGNALS  -  Smart Greenhouse Sensor Signal Generator
% ==========================================================================
% PURPOSE:
%   Generates realistic synthetic time-domain signals for five greenhouse
%   sensors:  soil moisture, temperature, humidity, CO2, and light.
%   Each signal is constructed to demonstrate LTI system concepts:
%     - Sinusoidal (periodic) components  → diurnal / climate cycles
%     - Step functions                     → setpoint changes / events
%     - Superposition of multiple sources  → CO2 photosynthesis + respiration
%     - Additive white Gaussian noise      → sensor measurement noise
%
% INPUTS:
%   t        - Time vector [seconds], e.g. linspace(0, 86400, 8640)
%   scenario - String selecting one of three demo scenarios:
%              'normal'    : typical healthy greenhouse operation
%              'drought'   : soil moisture drops, temperature rises
%              'overcast'  : reduced light, altered CO2 dynamics
%
% OUTPUT:
%   signals  - Struct with fields:
%              .soil_moisture   [%]
%              .temperature     [°C]
%              .humidity        [%RH]
%              .co2             [ppm]
%              .light           [lux]
%              .t               time vector [s]
%
% SIGNAL DESIGN NOTES (Weeks 1-4 LTI concepts):
%   * All signals are combinations of elementary signals: sinusoids, steps,
%     ramps, and impulse-derived decays — consistent with LTI superposition.
%   * Noise is additive, allowing denoising demonstrations in Week 10-12.
%   * Shifting: each sensor has a realistic phase offset (biological lag).
%   * Scaling: amplitude of each component can be scaled to simulate events.
% ==========================================================================

    if nargin < 2
        scenario = 'normal';
    end

    N  = length(t);
    Td = 86400;          % One day in seconds (period of diurnal cycle)
    w  = 2*pi / Td;      % Fundamental angular frequency [rad/s]

    % ------------------------------------------------------------------
    % 1. SOIL MOISTURE  [%]
    % ------------------------------------------------------------------
    % Models daily evapotranspiration cycle + irrigation pulses.
    % Uses: sinusoidal baseline + step-function irrigation events + noise.
    % ------------------------------------------------------------------
    moisture_base  = 60;                          % Mean moisture [%]
    moisture_amp   = 10;                          % Daily swing amplitude
    moisture_phase = pi;                          % Peak at midnight (plants dry during day)

    % Slow sinusoidal evaporation (daily cycle)
    soil_moisture  = moisture_base + moisture_amp * sin(w*t + moisture_phase);

    % Add irrigation pulse: step ON at 6 AM, step OFF at 6:15 AM
    t_irr_on  = 6 * 3600;
    t_irr_off = 6.25 * 3600;
    irrigation_step = 8 * (t >= t_irr_on & t < t_irr_off);  % +8% moisture pulse
    soil_moisture   = soil_moisture + irrigation_step;

    % Second irrigation at 3 PM (15 h)
    t_irr2_on  = 15 * 3600;
    t_irr2_off = 15.25 * 3600;
    soil_moisture = soil_moisture + 8*(t >= t_irr2_on & t < t_irr2_off);

    % Scenario modifiers
    switch lower(scenario)
        case 'drought'
            soil_moisture = soil_moisture - 15;    % Drier baseline
            moisture_amp  = 5;                     % Less daily variation
        case 'overcast'
            soil_moisture = soil_moisture + 5;     % Higher moisture (less evaporation)
    end

    % Additive noise  (SNR ≈ 30 dB)
    soil_moisture = soil_moisture + 0.5 * randn(1, N);
    soil_moisture = max(min(soil_moisture, 100), 0);   % Clamp to [0, 100]%

    % ------------------------------------------------------------------
    % 2. TEMPERATURE  [°C]
    % ------------------------------------------------------------------
    % Models greenhouse air temperature with:
    %   - Slow diurnal sinusoid (day/night cycle)
    %   - Step change representing heater activation at night
    %   - Superposition of 2nd harmonic for sharper noon peak
    % ------------------------------------------------------------------
    temp_base  = 22;          % Mean temperature [°C]
    temp_amp1  = 4;           % Fundamental diurnal amplitude
    temp_amp2  = 1;           % 2nd harmonic (sharpens midday peak)
    temp_phase = -pi/2;       % Peak at solar noon (~12:00)

    temperature = temp_base ...
                + temp_amp1 * sin(w*t + temp_phase) ...
                + temp_amp2 * sin(2*w*t + temp_phase);

    % Heater step: ON from 10 PM to 5 AM (+3°C boost)
    heater_on  = (t >= 22*3600) | (t < 5*3600);
    temperature = temperature + 3 * double(heater_on);

    % Scenario modifiers
    switch lower(scenario)
        case 'drought'
            temperature = temperature + 5;         % Hotter environment
        case 'overcast'
            temperature = temperature - 2;         % Cooler due to cloud cover
    end

    temperature = temperature + 0.3 * randn(1, N);    % Sensor noise

    % ------------------------------------------------------------------
    % 3. HUMIDITY  [%RH]
    % ------------------------------------------------------------------
    % Models relative humidity using:
    %   - Anti-phase with temperature (inverse relationship via physics)
    %   - Decaying exponential after misting event (LTI first-order response)
    %   - Superposition of ventilation disturbances
    % ------------------------------------------------------------------
    humid_base  = 70;
    humid_amp   = 15;
    humid_phase = pi/2;         % Anti-phase with temperature

    humidity = humid_base + humid_amp * sin(w*t + humid_phase);

    % Misting event at 8 AM: first-order exponential decay response
    % This models the LTI step response of the humidifier system: h(t)=A*e^(-t/tau)
    t_mist   = 8 * 3600;
    tau_mist = 3600;            % Time constant = 1 hour
    mist_boost = 15 * exp(-(t - t_mist) / tau_mist) .* (t >= t_mist);
    humidity = humidity + mist_boost;

    switch lower(scenario)
        case 'drought'
            humidity = humidity - 20;              % Very dry
        case 'overcast'
            humidity = humidity + 10;              % More humid, less evaporation
    end

    humidity = humidity + 0.8 * randn(1, N);
    humidity = max(min(humidity, 100), 0);

    % ------------------------------------------------------------------
    % 4. CO2 LEVEL  [ppm]
    % ------------------------------------------------------------------
    % Superposition of three sources (Weeks 1-4 superposition principle):
    %   a) Background atmospheric CO2 (constant ~400 ppm)
    %   b) Plant photosynthesis: removes CO2 during daylight (negative cosine)
    %   c) Plant respiration: continuous slow addition
    %   d) Ventilation disturbances: short pulses modeled as shifted steps
    % ------------------------------------------------------------------
    co2_atmospheric = 400;       % ppm baseline

    % Photosynthesis: reduces CO2 during day (cosine, peaks at noon)
    photo_amp   = 80;
    photo_phase = -pi/2;         % Peak reduction at noon
    co2_photo   = -photo_amp * cos(w*t + photo_phase) .* (t >= 6*3600 & t <= 20*3600);

    % Respiration (constant addition, slightly higher at night)
    co2_resp = 30 + 20 * double(t < 6*3600 | t > 20*3600);

    % Ventilation event: windows open 9 AM to 5 PM → step reduction
    co2_vent = -40 * double(t >= 9*3600 & t < 17*3600);

    co2 = co2_atmospheric + co2_photo + co2_resp + co2_vent;

    switch lower(scenario)
        case 'drought'
            co2 = co2 + 50;                        % Plants stressed, less photosynthesis
        case 'overcast'
            co2 = co2 + 30;                        % Less photosynthesis (less light)
    end

    co2 = co2 + 5 * randn(1, N);                  % Sensor noise

    % ------------------------------------------------------------------
    % 5. LIGHT INTENSITY  [lux]
    % ------------------------------------------------------------------
    % Models natural + artificial light:
    %   - Piecewise sinusoid for daylight (0 at night, half-sine during day)
    %   - Step addition from grow-lights in early morning / evening
    %   - Gaussian cloud shadow disturbance (time-shifted impulse response)
    % ------------------------------------------------------------------
    max_natural_lux = 50000;     % Clear sky midday [lux]

    % Natural daylight: half-wave rectified sinusoid (0 at night)
    light_natural = max_natural_lux * max(0, sin(w * (t - 6*3600)));
    % Zero out before 6 AM and after 6 PM
    light_natural = light_natural .* double(t >= 6*3600 & t <= 18*3600);

    % Artificial grow-lights: ON 5-7 AM and 6-8 PM
    grow_light_lux = 8000;
    light_artificial = grow_light_lux * double( ...
        (t >= 5*3600 & t < 7*3600) | (t >= 18*3600 & t < 20*3600));

    % Cloud shadow: Gaussian pulse at 2 PM (time-domain impulse response concept)
    t_cloud  = 14 * 3600;
    sigma_c  = 1800;             % Shadow width [s] ~ 30 minutes
    cloud_dip = -15000 * exp(-((t - t_cloud).^2) / (2*sigma_c^2));
    cloud_dip = cloud_dip .* (light_natural > 0);   % Only during daylight

    light = light_natural + light_artificial + cloud_dip;

    switch lower(scenario)
        case 'overcast'
            light = light * 0.3;                   % 70% reduction from clouds
    end

    light = max(light + 200 * randn(1, N), 0);    % Noise + non-negativity

    % ------------------------------------------------------------------
    % Package outputs
    % ------------------------------------------------------------------
    signals.t             = t;
    signals.soil_moisture = soil_moisture;
    signals.temperature   = temperature;
    signals.humidity      = humidity;
    signals.co2           = co2;
    signals.light         = light;
    signals.scenario      = scenario;

    % Store signal metadata for plotting labels
    signals.meta.names  = {'Soil Moisture', 'Temperature', 'Humidity', 'CO₂', 'Light'};
    signals.meta.fields = {'soil_moisture', 'temperature', 'humidity', 'co2', 'light'};
    signals.meta.units  = {'%', '°C', '%RH', 'ppm', 'lux'};
    signals.meta.colors = {'#2196F3', '#FF5722', '#00BCD4', '#4CAF50', '#FFC107'};

end
