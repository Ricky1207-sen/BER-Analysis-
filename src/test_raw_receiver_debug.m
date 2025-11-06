%% TEST HARNESS for raw_receiver_debug
nBits = 4096;
modulation = '16QAM';
Nfft = 256; Ncp = 64; pilot_spacing = 16; symbols = 10;
tx_sample_rate = 15.36e6; mitigation = 'baseline';

[tx, meta, ~, bits] = build_tx_waveform( ...
    nBits, modulation, Nfft, Ncp, pilot_spacing, symbols, tx_sample_rate, mitigation);

rx = add_awgn_channel(tx, meta.bits_per_symbol, 10); % 10 dB SNR test

% Attach original bits into meta for comparison
meta.bits = bits;

[rx_bits, dbg] = raw_receiver_debug(rx, meta);

fprintf('Original bits (first 20): %s\n', num2str(bits(1:20)'));
fprintf('Recovered bits (first 20): %s\n', num2str(rx_bits(1:20)'));
