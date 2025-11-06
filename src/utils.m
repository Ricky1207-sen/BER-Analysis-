function utils = utils()
% tiny utility namespace - call utils().funcName(...)
utils.set_seed = @set_seed;
utils.normalize_power = @normalize_power;

    function set_seed(seed)
        if nargin<1 || isempty(seed), seed = 42; end
        rng(seed,'twister');
    end

    function y = normalize_power(x)
        % Normalize complex waveform to unit average power
        y = x ./ sqrt(mean(abs(x).^2) + eps);
    end
end
