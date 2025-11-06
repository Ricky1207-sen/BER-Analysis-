function rx_bits = receiver_process(rx_signal, meta, per_symbol_sc)
% Receiver function to demodulate OFDM signal and obtain bits.
%
% Inputs:
%   - rx_signal: The received signal from the channel.
%   - meta: Metadata from the transmitter.
%   - per_symbol_sc: Cell array of subcarriers used per symbol.
%
% Output:
%   - rx_bits: The recovered bit stream.
    Nfft = meta.Nfft;
    Ncp = meta.Ncp;
    symbols = meta.symbols;
    pilot_spacing = meta.pilot_spacing;
    
    % Reshape the received signal into OFDM symbols
    len_ofdm_symbol = Nfft + Ncp;
    rx_ofdm_blocks = reshape(rx_signal, len_ofdm_symbol, symbols);
    
    % Initialize arrays for recovered symbols and channel estimates
    recovered_symbols_stream = [];
    
    for s = 1:symbols
        % --- 1. Remove CP and convert to frequency domain ---
        rx_ofdm_symbol = rx_ofdm_blocks(Ncp+1:end, s);
        rx_freq_domain = fftshift(fft(rx_ofdm_symbol));
        
        % --- 2. Channel Estimation and Equalization ---
        % Find pilot locations
        pilots_all = meta.pilots_all;
        if strcmpi(meta.mitigation, 'rand_sc_pilot_hop')
             shift = randi([0, max(0,pilot_spacing-1)]);
             pilots_idx = mod(pilots_all - 1 + shift, Nfft) + 1;
             pilots_idx(pilots_idx == 1) = [];
        else
            pilots_idx = pilots_all;
        end
        
        % Extract pilot symbols from the received signal
        rx_pilots = rx_freq_domain(pilots_idx);
        
        % Create reference pilots (normalized to pilot power)
        tx_pilots_ref = get_pilot_symbols(length(pilots_idx), meta.seed + s);
        if strcmpi(meta.mitigation, 'dsss')
             pilot_power = 1.0;
        else
            pilot_power = 2.0;
        end
        tx_pilots_ref = tx_pilots_ref * sqrt(pilot_power);
        % Estimate the channel response at pilot subcarriers
        H_est_pilots = rx_pilots ./ tx_pilots_ref;
        
        % Interpolate to estimate channel for all subcarriers
        all_subcarrier_idx = 1:Nfft;
        H_est = interp1(pilots_idx, H_est_pilots, all_subcarrier_idx, 'linear');
        
        % Equalize the received frequency-domain signal
        equalized_signal = rx_freq_domain ./ H_est.';
        
        % --- 3. Demodulation ---
        % Get data subcarriers
        used_sc = per_symbol_sc{s};
        equalized_data_subcarriers = equalized_signal(used_sc);
        % Demodulate the equalized data
        rx_symbols = ofdm_demod(equalized_data_subcarriers);
        recovered_symbols_stream = [recovered_symbols_stream; rx_symbols];
    end
    
    % --- 4. Convert symbols to bits ---
    rx_bits = symbols2bits(recovered_symbols_stream, meta.modulation);
    
    % --- Helper functions to match the transmitter ---
    
    function pilots = get_pilot_symbols(num_pilots, seed_in)
        % This function MUST BE IDENTICAL to the one in the transmitter
        rng(seed_in);
        bits_pilot = randi([0 1], num_pilots*2, 1);
        pilots = bits2symbols_mod(bits_pilot, 'QPSK');
    end

    function demodulated_symbols = ofdm_demod(equalized_data_subcarriers)
        demodulated_symbols = equalized_data_subcarriers;
    end
    
    function bits = symbols2bits(symbols, modulation)
        % This logic correctly inverts your transmitter's mapping
        
        % De-normalize the received symbols first
        switch upper(modulation)
            case 'BPSK'
                % BPSK is self-normalizing, no change
            case 'QPSK'
                symbols = symbols * sqrt(2);
            case '16QAM'
                symbols = symbols * sqrt(10);
            case '64QAM'
                symbols = symbols * sqrt(42);
        end
        
        % Slicing logic based on your transmitter's Gray code mapping
        switch upper(modulation)
            case 'BPSK'
                bits = (real(symbols) > 0);
            case 'QPSK'
                bits = zeros(length(symbols), 2);
                bits(:,1) = (real(symbols) < 0);
                bits(:,2) = (imag(symbols) < 0);
                bits = bits(:);
            case '16QAM'
                bits = zeros(length(symbols), 4);
                bits(:,1) = (real(symbols) > 0);
                bits(:,2) = (abs(real(symbols)) < 2);
                bits(:,3) = (imag(symbols) > 0);
                bits(:,4) = (abs(imag(symbols)) < 2);
                bits = bits(:);
            case '64QAM'
                bits = zeros(length(symbols), 6);
                bits(:,1) = (real(symbols) > 0);
                bits(:,2) = (abs(real(symbols)) < 4);
                bits(:,3) = (abs(real(symbols)) < 2);
                bits(:,4) = (imag(symbols) > 0);
                bits(:,5) = (abs(imag(symbols)) < 4);
                bits(:,6) = (abs(imag(symbols)) < 2);
                bits = bits(:);
            otherwise
                error('Unsupported modulation scheme.');
        end
    end
    
    % --- MODULATION functions from TX, needed for pilot generation ---
    function symbols_out = bits2symbols_mod(bits_in, modulation_scheme)
        bits_in = bits_in(:);
        switch upper(modulation_scheme)
            case 'BPSK'
                symbols_out = 2*bits_in - 1;
                symbols_out = complex(symbols_out, 0);
            case 'QPSK'
                bps = 2;
                remBits = mod(length(bits_in), bps);
                if remBits~=0, bits_in = [bits_in; zeros(bps-remBits,1)]; end
                B = reshape(bits_in, bps, []).';
                I = 1 - 2*B(:,1);
                Q = 1 - 2*B(:,2);
                symbols_out = (I + 1j*Q)/sqrt(2);
            case '16QAM'
                bps = 4;
                remBits = mod(length(bits_in), bps);
                if remBits~=0, bits_in = [bits_in; zeros(bps-remBits,1)]; end
                B = reshape(bits_in, bps, []).';
                I_bits = B(:,1:2);
                Q_bits = B(:,3:4);
                I = two_bit_gray_map(I_bits);
                Q = two_bit_gray_map(Q_bits);
                symbols_out = (I + 1j*Q)/sqrt(10);
            case '64QAM'
                bps = 6;
                remBits = mod(length(bits_in), bps);
                if remBits~=0, bits_in = [bits_in; zeros(bps-remBits,1)]; end
                B = reshape(bits_in, bps, []).';
                I_bits = B(:,1:3);
                Q_bits = B(:,4:6);
                I = three_bit_gray_map(I_bits);
                Q = three_bit_gray_map(Q_bits);
                symbols_out = (I + 1j*Q)/sqrt(42);
            otherwise
                error('Unsupported modulation: %s', modulation_scheme);
        end
    end
    
    function map_out = two_bit_gray_map(map_in)
        map_out = zeros(size(map_in, 1), 1);
        for n=1:size(map_in, 1)
            b = map_in(n, :);
            if b(1)==0 && b(2)==0, map_out(n) = -3;
            elseif b(1)==0 && b(2)==1, map_out(n) = -1;
            elseif b(1)==1 && b(2)==1, map_out(n) = 1;
            elseif b(1)==1 && b(2)==0, map_out(n) = 3;
            end
        end
    end

    function map_out = three_bit_gray_map(map_in)
        map_out = zeros(size(map_in, 1), 1);
        for n=1:size(map_in, 1)
            b = map_in(n, :);
            if b(1)==0 && b(2)==0 && b(3)==0, map_out(n) = -7;
            elseif b(1)==0 && b(2)==0 && b(3)==1, map_out(n) = -5;
            elseif b(1)==0 && b(2)==1 && b(3)==1, map_out(n) = -3;
            elseif b(1)==0 && b(2)==1 && b(3)==0, map_out(n) = -1;
            elseif b(1)==1 && b(2)==1 && b(3)==0, map_out(n) = 1;
            elseif b(1)==1 && b(2)==1 && b(3)==1, map_out(n) = 3;
            elseif b(1)==1 && b(2)==0 && b(3)==1, map_out(n) = 5;
            elseif b(1)==1 && b(2)==0 && b(3)==0, map_out(n) = 7;
            end
        end
    end
end