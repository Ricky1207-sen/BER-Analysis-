function rx_signal = add_awgn_channel(tx_signal, bits_per_symbol, EbN0_dB)
    % ADD_AWGN_CHANNEL - Assumes input signal is normalized to unit power
    
    N = length(tx_signal);
    
    % Convert EbN0 from dB to linear scale
    EbN0 = 10^(EbN0_dB / 10);
    
    % Calculate noise power based on EXPECTED unit signal power
    noise_power = 1 / (EbN0 * bits_per_symbol);
    
    % Generate complex AWGN
    noise_sigma = sqrt(noise_power / 2);
    noise = noise_sigma * (randn(N, 1) + 1i * randn(N, 1));
    
    % Add noise to signal
    rx_signal = tx_signal + noise;
end