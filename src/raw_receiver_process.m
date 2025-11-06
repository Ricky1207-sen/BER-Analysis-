function rx_bits = raw_receiver_process(rx_signal, meta)
% RAW_RECEIVER_PROCESS Demodulates the received signal without any equalization.
%
% Inputs:
%   - rx_signal: The received signal from the channel.
%   - meta: Metadata from the transmitter.
%
% Output:
%   - rx_bits: The recovered bit stream.

    Nfft = meta.Nfft;
    Ncp = meta.Ncp;
    symbols = meta.symbols;
    
    % --- Reshape the received signal into OFDM symbols ---
    len_ofdm_symbol = Nfft + Ncp;
    if mod(length(rx_signal), len_ofdm_symbol) ~= 0
        % If the received signal length doesn't exactly fit, truncate
        num_blocks = floor(length(rx_signal) / len_ofdm_symbol);
        rx_signal = rx_signal(1 : num_blocks * len_ofdm_symbol);
        symbols = min(symbols, num_blocks);
    end
    rx_ofdm_blocks = reshape(rx_signal, len_ofdm_symbol, symbols);
    
    % Preallocate output symbol stream
    if isfield(meta, 'pilots_all')
        num_pilots = numel(meta.pilots_all);
    else
        num_pilots = 0;
    end
    est_per_symbol = Nfft - 1 - num_pilots;
    recovered_symbols_stream = complex(zeros(est_per_symbol * symbols, 1));
    write_idx = 1;
    
    for s = 1:symbols
        % --- Remove CP and convert to frequency domain ---
        rx_ofdm_symbol_no_cp = rx_ofdm_blocks(Ncp+1:end, s);
        rx_freq_domain = fft(rx_ofdm_symbol_no_cp);
        
        % --- Get data subcarriers (all except DC and pilots) ---
        if isfield(meta, 'data_subcarriers') && ~isempty(meta.data_subcarriers)
            all_idx = meta.data_subcarriers(:);
        else
            all_idx = (1:Nfft).';
            all_idx(all_idx == 1) = []; % Remove DC subcarrier
            if isfield(meta, 'pilots_all') && ~isempty(meta.pilots_all)
                pilots = meta.pilots_all(:);
                pilots = pilots(pilots >=1 & pilots <= Nfft);
                all_idx(ismember(all_idx, pilots)) = [];
            end
        end
        
        rx_symbols = rx_freq_domain(all_idx);
        
        % --- Normalize symbols based on average power (keep original behaviour: skip BPSK) ---
        if isfield(meta, 'modulation') && ~strcmpi(meta.modulation, 'BPSK')
            symbol_power = mean(abs(rx_symbols).^2);
            if symbol_power > 0
                rx_symbols = rx_symbols / sqrt(symbol_power);
            end
        end

        n = numel(rx_symbols);
        recovered_symbols_stream(write_idx:write_idx + n - 1) = rx_symbols;
        write_idx = write_idx + n;
    end
    
    % Trim to actual written length
    recovered_symbols_stream = recovered_symbols_stream(1:write_idx-1);
    
    % --- Call the separate symbols2bits function ---
    rx_bits = symbols2bits(recovered_symbols_stream, meta.modulation);
end