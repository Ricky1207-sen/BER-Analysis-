function run_tx_tests()
addpath(fileparts(mfilename('fullpath')));
outdir = fullfile(fileparts(mfilename('fullpath')), '..', 'results');

% load one file and run quick checks
D = load(fullfile(outdir,'tx_baseline.mat'));
tx = D.tx_b; meta = D.meta_b;

fprintf('Waveform length: %d, mean power: %g\n', length(tx), mean(abs(tx).^2));
% check sample count per OFDM sym
Nfft = meta.Nfft; Ncp = meta.Ncp;
samples_per_sym = Nfft + Ncp;
fprintf('Samples per OFDM symbol: %d\n', samples_per_sym);

% quick plots (optional) - comment out if running on headless server
figure; plot(real(tx(1:200))), title('First 200 samples (real part)');
figure; plot(abs(fftshift(fft(tx(1:4096)))), '.'); title('Small FFT magnitude sample');

% PSD via simple periodogram (no toolbox)
N = 4096;
Xf = fft(tx(1:min(N,length(tx))), N);
f = (0:N-1)/N * meta.tx_sample_rate;
figure; plot(f/1e6, 20*log10(abs(fftshift(Xf)) + eps));
title('Example spectrum (dB)');

end
