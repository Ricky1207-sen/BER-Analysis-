%% Main Simulation Script for BER Analysis (Raw Only)
clear;
close all;
clc;

%% Setup Parameters for Simulation
modulation_schemes = {'BPSK', 'QPSK', '16QAM', '64QAM'};
EbN0_dB_range = 0:2:16; % Range of Eb/N0 values to simulate
KFactor_dB_value = 3;   % K-factor for Rician channel

% These are fixed for this simulation run
nBits = 8192;
Nfft = 256;
Ncp = 64;
pilot_spacing = 16;
symbols = 40;
tx_sample_rate = 15.36e6;
mitigation = 'baseline';

% Initialize BER result matrices for all scenarios
ber_awgn_raw     = zeros(length(modulation_schemes), length(EbN0_dB_range));
ber_rayleigh_raw = zeros(length(modulation_schemes), length(EbN0_dB_range));
ber_rician_raw   = zeros(length(modulation_schemes), length(EbN0_dB_range));

%% Simulation Loop
for m = 1:length(modulation_schemes)
    current_modulation = modulation_schemes{m};
    
    % Get bits per symbol for the current modulation
    switch upper(current_modulation)
        case 'BPSK',  bits_per_symbol = 1;
        case 'QPSK',  bits_per_symbol = 2;
        case '16QAM', bits_per_symbol = 4;
        case '64QAM', bits_per_symbol = 6;
        otherwise, error('Unsupported modulation: %s', current_modulation);
    end
    
    fprintf('Simulating for %s...\n', current_modulation);
    
    % --- Transmitter Side ---
    [tx_signal_bb, meta, per_symbol_sc, original_bits] = build_tx_waveform( ...
        nBits, current_modulation, Nfft, Ncp, pilot_spacing, symbols, ...
        tx_sample_rate, mitigation);
    
    for i = 1:length(EbN0_dB_range)
        current_EbN0_dB = EbN0_dB_range(i);
        %% AWGN Channel & Receiver
        rx_awgn = add_awgn_channel(tx_signal_bb, bits_per_symbol, current_EbN0_dB);
        rx_bits_awgn_raw = raw_receiver_process(rx_awgn, meta);
        % --- FIX: ensure bit lengths match before BER calculation ---
        N = min(length(original_bits), length(rx_bits_awgn_raw));
        [~, ber_awgn_raw(m, i)] = biterr(original_bits(1:N), rx_bits_awgn_raw(1:N));
        %% Rayleigh Channel & Receiver
        rx_rayleigh = add_rayleigh_channel(tx_signal_bb, bits_per_symbol, ...
            current_EbN0_dB, tx_sample_rate);
        rx_bits_rayleigh_raw = raw_receiver_process(rx_rayleigh, meta);
        N = min(length(original_bits), length(rx_bits_rayleigh_raw));
        [~, ber_rayleigh_raw(m, i)] = biterr(original_bits(1:N), rx_bits_rayleigh_raw(1:N));
        %% Rician Channel & Receiver
        rx_rician = add_rician_channel(tx_signal_bb, bits_per_symbol, ...
            current_EbN0_dB, tx_sample_rate, KFactor_dB_value);
        rx_bits_rician_raw = raw_receiver_process(rx_rician, meta);
        N = min(length(original_bits), length(rx_bits_rician_raw));
        [~, ber_rician_raw(m, i)] = biterr(original_bits(1:N), rx_bits_rician_raw(1:N));
    end
end
% -------------------------------------------------------------------------
%% 2. BER Visualization
figure;
% --- AWGN Plot ---
subplot(3,1,1);
semilogy(EbN0_dB_range, ber_awgn_raw(1,:), 'b-o'); % BPSK
hold on;
semilogy(EbN0_dB_range, ber_awgn_raw(2,:), 'r-x'); % QPSK
semilogy(EbN0_dB_range, ber_awgn_raw(3,:), 'g-s'); % 16QAM
semilogy(EbN0_dB_range, ber_awgn_raw(4,:), 'm-d'); % 64QAM
hold off;
title('AWGN Channel');
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend(modulation_schemes, 'Location', 'southwest');
grid on; ylim([1e-5 1]); 
% --- Rayleigh Plot ---
subplot(3,1,2);
%{
semilogy(EbN0_dB_range, ber_rayleigh_raw(1,:), 'b-o');
hold on;
semilogy(EbN0_dB_range, ber_rayleigh_raw(2,:), 'r-x');
semilogy(EbN0_dB_range, ber_rayleigh_raw(3,:), 'g-s');
semilogy(EbN0_dB_range, ber_rayleigh_raw(4,:), 'm-d');
hold off; 
%}
semilogy(EbN0_dB_range, ber_rician_raw(1,:), 'b-o');
hold on;
semilogy(EbN0_dB_range, ber_rician_raw(2,:), 'r-x');
semilogy(EbN0_dB_range, ber_rician_raw(3,:), 'g-s');
semilogy(EbN0_dB_range, ber_rician_raw(4,:), 'm-d');
hold off;

title('Rayleigh Fading Channel');
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend(modulation_schemes, 'Location', 'southwest');
grid on; ylim([1e-5 1]);
% --- Rician Plot ---
subplot(3,1,3);
semilogy(EbN0_dB_range, ber_rician_raw(1,:), 'b-o');
hold on;
semilogy(EbN0_dB_range, ber_rician_raw(2,:), 'r-x');
semilogy(EbN0_dB_range, ber_rician_raw(3,:), 'g-s');
semilogy(EbN0_dB_range, ber_rician_raw(4,:), 'm-d');
hold off;
title('Rician Fading Channel');
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend(modulation_schemes, 'Location', 'southwest');
grid on; ylim([1e-5 1]);
sgtitle('BER Analysis for Different Modulation Schemes and Channels');
% -------------------------------------------------------------------------
%% 3. CONSTELLATION PLOTS for single Eb/N0 point
final_modulation = modulation_schemes{end}; % 64QAM
final_EbN0_dB = EbN0_dB_range(end);
final_bits_per_symbol = 6;
[tx_signal_bb, meta, per_symbol_sc, original_bits] = build_tx_waveform( ...
    nBits, final_modulation, Nfft, Ncp, pilot_spacing, symbols, ...
    tx_sample_rate, mitigation);
rx_awgn_plot = add_awgn_channel(tx_signal_bb, final_bits_per_symbol, final_EbN0_dB);
rx_rayleigh_plot = add_rayleigh_channel(tx_signal_bb, final_bits_per_symbol, final_EbN0_dB, tx_sample_rate);
rx_rician_plot = add_rician_channel(tx_signal_bb, final_bits_per_symbol, final_EbN0_dB, tx_sample_rate, KFactor_dB_value);
figure;
subplot(1,3,1);
scatter(real(rx_awgn_plot), imag(rx_awgn_plot), 'filled');
title(['AWGN Constellation (', final_modulation, ', ', num2str(final_EbN0_dB), ' dB)']);
xlabel('In-Phase'); ylabel('Quadrature'); axis square; grid on;
subplot(1,3,2);
scatter(real(rx_rayleigh_plot), imag(rx_rayleigh_plot), 'filled');
title(['Rayleigh Constellation (', final_modulation, ', ', num2str(final_EbN0_dB), ' dB)']);
xlabel('In-Phase'); ylabel('Quadrature'); axis square; grid on;
subplot(1,3,3);
scatter(real(rx_rician_plot), imag(rx_rician_plot), 'filled');
title(['Rician Constellation (', final_modulation, ', ', num2str(final_EbN0_dB), ' dB)']);
xlabel('In-Phase'); ylabel('Quadrature'); axis square; grid on;
% -------------------------------------------------------------------------
%% 4. Visualize and Verify Bit Stream Recovery
num_bits_to_show = 50;
fprintf('\n--- Verifying Bit Stream Recovery ---\n');
rx_bits_awgn_raw     = raw_receiver_process(rx_awgn_plot, meta);
rx_bits_rayleigh_raw = raw_receiver_process(rx_rayleigh_plot, meta);
rx_bits_rician_raw   = raw_receiver_process(rx_rician_plot, meta);
fprintf('\nOriginal Bit Stream (first %d bits):\n', num_bits_to_show);
fprintf('%d', original_bits(1:num_bits_to_show));
fprintf('\n');
figure;
subplot(4,1,1);
stem(1:num_bits_to_show, original_bits(1:num_bits_to_show), 'filled');
title('Original Bit Stream'); ylim([-0.2 1.2]); grid on;
subplot(4,1,2);
stem(1:num_bits_to_show, rx_bits_awgn_raw(1:num_bits_to_show), 'filled');
title('Recovered Bits (AWGN, Raw)'); ylim([-0.2 1.2]); grid on;
subplot(4,1,3);
stem(1:num_bits_to_show, rx_bits_rayleigh_raw(1:num_bits_to_show), 'filled');
title('Recovered Bits (Rayleigh, Raw)'); ylim([-0.2 1.2]); grid on;
subplot(4,1,4);
stem(1:num_bits_to_show, rx_bits_rician_raw(1:num_bits_to_show), 'filled');
title('Recovered Bits (Rician, Raw)'); ylim([-0.2 1.2]); grid on;