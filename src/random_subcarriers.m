function used = random_subcarriers(Nfft, occupancy, seed)
% choose occupancy subcarriers randomly, avoid DC (index 1)
if nargin>2 && ~isempty(seed)
    rng(seed,'twister');
end
all_idx = 1:Nfft;
all_idx(all_idx==1) = []; % drop DC
if occupancy > length(all_idx)
    error('occupancy too large');
end
perm = randperm(length(all_idx), occupancy);
used = sort(all_idx(perm))';
end
