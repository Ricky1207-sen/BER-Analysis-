function tx_spread = dsss_spread(tx, code)
% tx: column vector (time-domain samples)
% code: column vector of ±1 chips
% result length = length(tx) * length(code)
if isempty(tx)
    tx_spread = [];
    return;
end
tx_spread = kron(tx, code(:)); % repeats each sample by code and multiplies
end
