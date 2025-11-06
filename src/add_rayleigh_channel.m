function rx_signal = add_rayleigh_channel(tx_signal, bits_per_symbol, EbN0_dB, sample_rate)
% Simulates a Rayleigh fading channel with AWGN without Communications or Signal Processing Toolboxes.
% This function generates a time-varying Rayleigh fading coefficient
% and applies it to the input signal before adding noise.

    % Define physical parameters
    speed_kmph = 5; % Example: 5 km/h for a pedestrian
    carrier_freq_Hz = 3.5e9; % Example: 3.5 GHz for 5G
    c = 3e8; % Speed of light
    
    % Calculate max Doppler shift
    fd = (speed_kmph * 1000 / 3600) * carrier_freq_Hz / c;
    
    % Number of samples
    N = length(tx_signal);
    
    % Generate complex Gaussian process with unit variance
    h_rayleigh = (randn(1, N) + 1i * randn(1, N)) / sqrt(2);
    
    % Filter the random process to simulate the Doppler spectrum.
    % We replace the `butter` function with a simple moving average filter.
    filter_length = round(sample_rate / (10 * fd));
    if filter_length < 2
        filter_length = 2; % Minimum filter length
    end
    
    % Apply the moving average filter
    h_rayleigh = filter(ones(1, filter_length)/filter_length, 1, h_rayleigh);
    % Normalize channel gain to have a mean power of 1
    h_rayleigh = h_rayleigh / sqrt(mean(abs(h_rayleigh).^2));
    
    % --- Apply the fading to the signal ---
    faded_signal = tx_signal .* h_rayleigh.';
    
    % --- Add AWGN based on the *original* signal power ---
    EbN0 = 10^(EbN0_dB/10);
    EsN0 = EbN0 * bits_per_symbol;
    
    % Calculate the transmitted signal energy
    E_s = mean(abs(tx_signal).^2);
    
    % Calculate the noise variance
    if E_s > 0
        N0 = E_s / EsN0;
    else
        N0 = 0; % Avoid division by zero
    end
    
    % Generate complex AWGN
    noise = sqrt(N0/2) * (randn(size(faded_signal)) + 1i * randn(size(faded_signal)));
    
    % Add noise to the faded signal
    rx_signal = faded_signal + noise;
end