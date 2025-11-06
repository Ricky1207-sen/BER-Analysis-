function save_tx_configs()
addpath(fileparts(mfilename('fullpath')));
outdir = fullfile(fileparts(mfilename('fullpath')), '..', 'results');
if ~exist(outdir,'dir'), mkdir(outdir); end

seed = 20250830;
% Baseline
[tx_b, meta_b, scb] = build_tx_waveform(8192, 'QPSK', 256, 64, 16, 40, 15.36e6, 'baseline', 13, [], seed);
save(fullfile(outdir,'tx_baseline.mat'), 'tx_b', 'meta_b', 'scb');

% DSSS
[tx_d, meta_d, scd] = build_tx_waveform(8192, 'QPSK', 256, 64, 16, 40, 15.36e6, 'dsss', 13, [], seed);
save(fullfile(outdir,'tx_dsss.mat'), 'tx_d', 'meta_d', 'scd');

% Random subcarriers + pilot hop
[tx_r, meta_r, scr] = build_tx_waveform(8192, 'QPSK', 256, 64, 16, 40, 15.36e6, 'rand_sc_pilot_hop', 13, 192, seed);
save(fullfile(outdir,'tx_rand_sc_pilot_hop.mat'), 'tx_r', 'meta_r', 'scr');

fprintf('Saved tx files to %s\n', outdir);
end
