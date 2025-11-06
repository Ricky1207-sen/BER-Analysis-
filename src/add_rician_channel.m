function rx_signal = add_rician_channel(tx_signal, bits_per_symbol, EbN0_dB, sample_rate, KFactor_dB)
% Simulates a Rician fading channel with AWGN without Communications or Signal Processing Toolboxes.

    % Define physical parameters
    speed_kmph = 5; % Example: 5 km/h for a pedestrian
    carrier_freq_Hz = 3.5e9; % Example: 3.5 GHz for 5G
    c = 3e8; % Speed of light
    
    % Calculate max Doppler shift
    fd = (speed_kmph * 1000 / 3600) * carrier_freq_Hz / c;
    
    % Convert K-factor from dB to linear scale
    KFactor_linear = 10^(KFactor_dB/10);
    
    % Number of samples
    N = length(tx_signal);
    
    % --- 1. Generate the Rayleigh (NLOS) component ---
    h_nlos = (randn(1, N) + 1i * randn(1, N)) / sqrt(2);
    
    % Apply a moving average filter to simulate Doppler effect
    filter_length = round(sample_rate / (10 * fd));
    if filter_length < 2
        filter_length = 2;
    end
    h_nlos = filter(ones(1, filter_length)/filter_length, 1, h_nlos);
    
    % --- 2. Generate the LOS component (a complex sinusoid) ---
    time_vector = (0:N-1) / sample_rate;
    los_doppler_shift = 0.5 * fd; % A small Doppler shift for the LOS component
    h_los = exp(1i * 2 * pi * los_doppler_shift * time_vector);
    
    % --- 3. Combine LOS and NLOS components ---
    h_rician = sqrt(KFactor_linear / (KFactor_linear + 1)) * h_los + ...
               sqrt(1 / (KFactor_linear + 1)) * h_nlos;
    
    % Apply the fading to the signal
    faded_signal = tx_signal .* h_rician.';
    
    % Normalize the faded signal to unit power before adding AWGN
faded_power = mean(abs(faded_signal).^2);
if faded_power > 0
    faded_signal_normalized = faded_signal / sqrt(faded_power);
else
    faded_signal_normalized = faded_signal;
end

% Add AWGN (using the manual function)
rx_signal = add_awgn_channel(faded_signal_normalized, bits_per_symbol, EbN0_dB);

% Scale back to original faded power (if needed for consistency)
if faded_power > 0
    rx_signal = rx_signal * sqrt(faded_power);
end
end