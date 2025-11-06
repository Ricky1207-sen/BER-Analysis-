function [tx_sym, remaining] = ofdm_mod(data_syms, Nfft, Ncp, used_subcarriers, pilots_idx, pilot_power, seed)
% data_syms: column vector of complex QAM symbols (may be longer than capacity)
% used_subcarriers, pilots_idx: vectors of bin indices (1..Nfft)
% pilot_power: scalar (amplitude^2 scaling applied to pilots)
% returns tx_sym (time-domain with CP) and remaining (symbols not placed)
if nargin>=7 && ~isempty(seed)
    rng(seed,'twister');
end

X = zeros(Nfft,1);
% BPSK pilots (random ±1) scaled by sqrt(pilot_power)
p = (2*randi([0 1], length(pilots_idx),1) - 1) * sqrt(pilot_power);
X(pilots_idx) = p;

data_positions = setdiff(used_subcarriers(:), pilots_idx(:));
nPlace = min(length(data_positions), length(data_syms));
if nPlace>0
    X(data_positions(1:nPlace)) = data_syms(1:nPlace);
end

if length(data_syms) > nPlace
    remaining = data_syms(nPlace+1:end);
else
    remaining = [];
end

% Calculate the EXPECTED power after IFFT
% The IFFT scales the power by 1/Nfft, so we need to compensate
num_active_subcarriers = length(pilots_idx) + nPlace;
if num_active_subcarriers > 0
    % Calculate average power per active subcarrier
    avg_power_per_subcarrier = (sum(abs(p).^2) + sum(abs(data_syms(1:nPlace)).^2)) / num_active_subcarriers;
    
    % Normalize so that time-domain signal has unit power
    normalization_factor = sqrt(avg_power_per_subcarrier * num_active_subcarriers / Nfft);
    if normalization_factor > 0
        X = X / normalization_factor;
    end
end

% IFFT (MATLAB expects DC at index 1)
x = ifft(X);
cp = x(end - Ncp + 1 : end);
tx_sym = [cp; x];
end