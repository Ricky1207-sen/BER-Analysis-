
function [tx, meta, per_symbol_sc,bits] = build_tx_waveform( ...
    nBits, modulation, Nfft, Ncp, pilot_spacing, symbols, tx_sample_rate, mitigation, ...
    spreading_L, rand_occupancy, seed)
%bits = generate_bits(nBits, seed);
% BUILD_TX_WAVEFORM Build an OFDM TX waveform with optional DSSS or subcarrier randomization
%   [tx, meta, per_symbol_sc] = build_tx_waveform(...)
%
%   Now also shows plots + prints summary automatically.

% Default arguments 
if nargin<1 || isempty(nBits),        nBits = 8192;         end
if nargin<2 || isempty(modulation),   modulation = 'QPSK';  end
if nargin<3 || isempty(Nfft),         Nfft = 256;           end
if nargin<4 || isempty(Ncp),          Ncp = 64;             end
if nargin<5 || isempty(pilot_spacing),pilot_spacing = 16;   end
if nargin<6 || isempty(symbols),      symbols = 40;         end
if nargin<7 || isempty(tx_sample_rate), tx_sample_rate = 15.36e6; end
if nargin<8 || isempty(mitigation),   mitigation = 'baseline'; end
if nargin<9 || isempty(spreading_L),  spreading_L = 13;     end
if nargin<10 || isempty(rand_occupancy), rand_occupancy = Nfft - 1; end
if nargin<11 || isempty(seed),        seed = 2025;          end

% Setup RNG & utils 
u = utils();      
u.set_seed(seed);

% Generate symbol stream 
bits = generate_bits(nBits, seed); 
%display(bits)
symbols_stream = bits2symbols(bits, modulation);  

% Subcarrier / pilot setup 
all_idx = (1:Nfft).';
all_idx(all_idx == 1) = [];    
default_occupancy = length(all_idx);

if isempty(rand_occupancy) || rand_occupancy > default_occupancy
    rand_occupancy = default_occupancy;
end

pilots_all = pilot_grid(Nfft, pilot_spacing);   

per_symbol_sc = cell(symbols,1);
tx_blocks = cell(symbols,1);
remaining = symbols_stream;

% Per-OFDM-symbol mapping 
for s = 1:symbols
    if strcmpi(mitigation, 'rand_sc_pilot_hop')
        used_sc = random_subcarriers(Nfft, rand_occupancy, seed + s);
        shift = randi([0, max(0,pilot_spacing-1)]);
        pilots_idx = mod(pilots_all - 1 + shift, Nfft) + 1;
        pilots_idx(pilots_idx == 1) = [];
    else
        used_sc = all_idx;
        pilots_idx = pilots_all;
    end

    per_symbol_sc{s} = used_sc;

    if strcmpi(mitigation,'dsss')
        pilot_power = 1.0;
    else
        pilot_power = 1.0;
    end

    [tx_sym, remaining] = ofdm_mod(remaining, Nfft, Ncp, used_sc, pilots_idx, pilot_power, seed + s);
    tx_blocks{s} = tx_sym;

    if isempty(remaining)
        extra_bits = generate_bits(nBits, seed + s*1000);
        remaining = bits2symbols(extra_bits, modulation);
    end
end

tx = vertcat(tx_blocks{:});   

% Optional DSSS spreading 
if strcmpi(mitigation, 'dsss')
    code = barker_code(spreading_L);  
    tx = dsss_spread(tx, code);       
end

% Normalize power 
tx = u.normalize_power(tx);

% Metadata
bps = 0;
if strcmpi(modulation,'BPSK'),  bps = 1; end
if strcmpi(modulation,'QPSK'),  bps = 2; end
if strcmpi(modulation,'16QAM'), bps = 4; end
if strcmpi(modulation,'64QAM'), bps = 6; end

meta = struct();
meta.nBits = nBits;
meta.modulation = modulation;
meta.Nfft = Nfft;
meta.Ncp = Ncp;
meta.pilot_spacing = pilot_spacing;
meta.symbols = symbols;
meta.tx_sample_rate = tx_sample_rate;
meta.mitigation = mitigation;
if strcmpi(mitigation,'dsss')
    meta.spreading_L = spreading_L;
else
    meta.spreading_L = [];
end
if strcmpi(mitigation,'rand_sc_pilot_hop')
    meta.rand_occupancy = rand_occupancy;
else
    meta.rand_occupancy = [];
end
meta.seed = seed;
meta.bits_per_symbol = bps;
meta.waveform_len = length(tx);
meta.per_symbol_sc = per_symbol_sc;
meta.pilots_all = pilots_all;

% Demonstration Output 
fprintf('\n--- TX Waveform Generated ---\n');
fprintf('Modulation       : %s\n', modulation);
fprintf('FFT Size         : %d\n', Nfft);
fprintf('CP Length        : %d\n', Ncp);
fprintf('OFDM Symbols     : %d\n', symbols);
fprintf('Bits per Symbol  : %d\n', bps);
fprintf('Waveform Length  : %d samples\n', length(tx));
fprintf('Sample Rate      : %.2f MHz\n', tx_sample_rate/1e6);

% Sep 1: Plot random bits 
figure; stem(bits(1:40),'filled');
title('Input Bit Stream (first 40 bits)');
xlabel('Bit Index'); ylabel('Value (0 or 1)'); grid on;

% ---- Step 2: QPSK symbols (scatterplot already done) ----
figure; scatter(real(symbols_stream), imag(symbols_stream), 'filled');
title('QPSK Constellation (Transmitter Output of Modulator)');
xlabel('In-Phase'); ylabel('Quadrature'); grid on; axis square;

% ---- Step 3: OFDM symbol before CP ----
ofdm_sym = ifft(fftshift(per_symbol_sc{1}));  % first OFDM symbol, no CP
 % first OFDM symbol, no CP
figure; plot(real(ofdm_sym));
title('OFDM Symbol (time-domain, before CP)');
xlabel('Sample Index'); ylabel('Amplitude'); grid on;

% ---- Step 4: OFDM symbol with CP ----
cp_len = meta.Ncp;  % <- fixed
ofdm_sym_cp = [ofdm_sym(end-cp_len+1:end); ofdm_sym];
figure; plot(real(ofdm_sym_cp));
title('OFDM Symbol (time-domain, with CP)');
xlabel('Sample Index'); ylabel('Amplitude'); grid on;


% ---- Step 5: Final transmit waveform ----
figure; plot(real(tx));
title('Final Transmit Waveform (multiple OFDM symbols)');
xlabel('Sample Index'); ylabel('Amplitude'); grid on;

end
