function bits = generate_bits(nBits, seed)
if nargin>1 && ~isempty(seed)
    rng(seed,'twister');
end
bits = randi([0 1], nBits, 1);
end
