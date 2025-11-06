function levels = three_bit_gray_map(bits3)
% bits3: Nx3 array (columns are [b1 b2 b3])
% mapping: [000 +7, 001 +5, 010 +1, 011 +3, 100 -7, 101 -5, 110 -1, 111 -3]
if isempty(bits3)
    levels = [];
    return;
end
idx = bits3(:,1)*4 + bits3(:,2)*2 + bits3(:,3); % 0..7
map = [7; 5; 1; 3; -7; -5; -1; -3];
levels = map(idx+1);
end
