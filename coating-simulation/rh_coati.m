function rh_coati(RH, temp_C)

% Simulates coating with evaporation during spray only
% Usage: rh_coati(0.32, 38)

%% Fixed Parameters
spray_rates = [300, 400, 550, 700, 800, 950, 1100]; % g/min
durations = [2, 4, 10, 12, 14, 16, 16];             % hours

solvent_frac = 0.91;
solids_frac = 0.07;

total_hours = sum(durations);
area = 1.15;               % m² surface area
MW = 59.66;                 % g/mol (assume average)
R = 8.314;                 % J/mol·K
T_K = temp_C + 273.15;

% Antoine Constants for IPA
A = 8.20417; B = 1642.89; C = 230.3;
p_sat_mmHg = 10^(A - B / (temp_C + C));
p_sat_Pa = p_sat_mmHg * 133.322;  % convert to Pascals

% Mass Transfer Coefficient (approximate, can be tuned)
k_g = 1e-7;  % kg/m²/s/Pa

% Mass Accumulators
cum_solids = 0;
cum_volatiles = 0;

% Output trackers
LOD = zeros(1, total_hours);
SOLIDS = zeros(1, total_hours);
VOLATILES = zeros(1, total_hours);

hr = 1;

for i = 1:length(spray_rates)
    rate_kgph = spray_rates(i)/1000 * 60;  % g/min → kg/hr
    H = durations(i);

    for t = 1:H
        % === Incoming Mass ===
        in_solids = rate_kgph * solids_frac;
        in_volatiles = rate_kgph * solvent_frac;

        % === Flash Evaporation ===
        flash_frac = 0.908;  % assume 90% evaporates instantly
        flash_loss = in_volatiles * flash_frac;
        retained_volatiles = in_volatiles - flash_loss;

        % === Accumulate ===
        cum_solids = cum_solids + in_solids;
        cum_volatiles = cum_volatiles + retained_volatiles;

        % === Area-Based Flux Evaporation ===
        J = k_g * p_sat_Pa * (1 - RH);  % kg/m²/s
        J_hr = J * 3600;                % kg/m²/hr
        evap_loss = min(cum_volatiles, J_hr * area);  % limit by available volatiles
        cum_volatiles = max(cum_volatiles - evap_loss, 0);

        % === Record ===
        total_mass = cum_solids + cum_volatiles;
        LOD(hr) = 100 * cum_volatiles / total_mass;
        SOLIDS(hr) = cum_solids;
        VOLATILES(hr) = cum_volatiles;

        hr = hr + 1;
    end
end

%% Output
fprintf('\n=== RESULTS FOR %.0f°C, %.0f%% RH ===\n', temp_C, RH * 100);
fprintf('Final LOD: %.2f%%\n', LOD(end));
fprintf('Final Solids: %.1f kg\n', cum_solids);
fprintf('Final Volatiles: %.1f kg\n', cum_volatiles);
fprintf('Evaporation Flux: %.3f kg/m²/hr\n', J_hr);

%% Plot
figure('Position', [100 100 800 600]);

subplot(2,1,1);
plot(LOD, 'b-', 'LineWidth', 2);
xlabel('Hour'); ylabel('LOD (%)'); title('Loss on Drying (LOD) vs Time');
grid on; yline(7, '--r', 'Target 7%');

subplot(2,1,2);
plot(SOLIDS, 'k-', 'LineWidth', 2); hold on;
plot(VOLATILES, 'm--', 'LineWidth', 2);
xlabel('Hour'); ylabel('Mass (kg)');
legend('Solids','Volatiles'); grid on;
title('Solids & Volatiles Accumulation');
end
