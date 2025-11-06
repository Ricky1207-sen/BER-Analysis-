function [rx_bits, debug_out] = raw_receiver_debug(rx, meta)
% RAW_RECEIVER_DEBUG  Debug version of receiver
%   Prints first OFDM symbol constellation bins and bit comparison

Nfft = meta.Nfft;
Ncp  = meta.Ncp;
bps  = meta.bits_per_symbol;

ofdm_len = Nfft + Ncp;
nSymbols = floor(length(rx)/ofdm_len);

all_rx_bits = [];
debug_out = struct();

% --- process first OFDM symbol only (for clarity) ---
rx_first = rx(1:ofdm_len);
rx_no_cp = rx_first(Ncp+1:end);

% FFT with shift (to match TX which did ifft(fftshift()))
rx_fd = fftshift(fft(rx_no_cp));

% Extract same subcarriers as TX
used = meta.per_symbol_sc{1};
rx_sym = rx_fd(used);

% --- normalize (skip for BPSK, do for others) ---
if bps > 1
    rx_sym = rx_sym / sqrt(mean(abs(rx_sym).^2));
end

% Demap
rx_bits_first = symbols2bits(rx_sym, meta.modulation);

% Save
all_rx_bits = [all_rx_bits; rx_bits_first(:)];

% --- Debug prints ---
disp('--- DEBUG OUTPUT ---');
fprintf('Modulation: %s  |  Bits per symbol: %d\n', meta.modulation, bps);
fprintf('Used subcarrier indices (first 12):\n'); disp(used(1:min(12,end)).');

fprintf('RX constellation values (first 12 subcarriers):\n');
disp([real(rx_sym(1:min(12,end))).' ; imag(rx_sym(1:min(12,end))).']);

if isfield(meta,'bits')
    fprintf('First 40 TX bits:\n'); disp(meta.bits(1:40).');
end
fprintf('First 40 RX bits:\n'); disp(rx_bits_first(1:40).');

% Return results
rx_bits = all_rx_bits;
debug_out.used_sc = used;
debug_out.rx_sym = rx_sym;
end
