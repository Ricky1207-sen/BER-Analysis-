function code = barker_code(L)
% Return column vector of ±1 chips
if L==13
    code = [+1 +1 +1 +1 +1 -1 -1 +1 +1 -1 +1 -1 +1]';
elseif L==7
    code = [+1 +1 +1 -1 -1 +1 -1]';
else
    % fallback PRN ±1
    rng(123);
    code = 2*randi([0 1], L,1) - 1;
end
end
