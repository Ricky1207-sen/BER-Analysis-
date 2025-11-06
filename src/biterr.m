function [num_errors, ber] = biterr(A, B)
% BITERR Calculates the number of bit errors and the BER.
% This is a manual implementation to replace the Communications Toolbox function.
%
% Inputs:
%   - A: The original bit stream.
%   - B: The received bit stream.
%
% Outputs:
%   - num_errors: The number of mismatched bits.
%   - ber: The Bit Error Rate.

    % Ensure the vectors are of the same length
    if length(A) ~= length(B)
        warning('Input vectors are not of the same length. BER will be calculated based on the shorter vector.');
    end
    
    N = min(length(A), length(B));
    
    % Calculate the number of errors
    num_errors = sum(A(1:N) ~= B(1:N));
    
    % Calculate the BER
    ber = num_errors / N;
end