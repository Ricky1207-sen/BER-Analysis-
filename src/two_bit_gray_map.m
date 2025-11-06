function levels = two_bit_gray_map(bits2)
% bits2: Nx2 array (columns are [b1 b2])
% returns column vector of levels {+3,+1,-3,-1}
if isempty(bits2)
    levels = [];
    return;
end
idx = bits2(:,1)*2 + bits2(:,2); % 0..3
map = [3; 1; -3; -1];
levels = map(idx+1);
end
