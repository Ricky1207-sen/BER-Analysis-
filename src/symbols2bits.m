function bits = symbols2bits(symbols, modulation)
% SYMBOLS2BITS Demodulates symbols to bits with exact mapping matching transmitter
    M = upper(modulation);
    symbols = symbols(:);
    
    switch M
        case 'BPSK'
            % Simple threshold detection (0 -> -1, 1 -> +1)
            bits = double(real(symbols) >= 0);
            
        case 'QPSK'
            % QPSK demodulation - matches transmitter: (I + 1j*Q)/sqrt(2)
            % where I = 1 - 2*b1, Q = 1 - 2*b2
            symbols = symbols * sqrt(2); % Remove normalization
            
            bits = zeros(2 * numel(symbols), 1);
            for k = 1:numel(symbols)
                real_part = real(symbols(k));
                imag_part = imag(symbols(k));
                
                % Reverse mapping: I = 1 - 2*b1 => b1 = (1 - I)/2
                bits(2*k-1) = double((1 - real_part) / 2 >= 0.5);
                % Reverse mapping: Q = 1 - 2*b2 => b2 = (1 - Q)/2
                bits(2*k) = double((1 - imag_part) / 2 >= 0.5);
            end
            
        case '16QAM'
            % 16QAM demodulation - remove normalization first
            symbols = symbols * sqrt(10);
            
            bits = zeros(4 * numel(symbols), 1);
            for k = 1:numel(symbols)
                real_part = real(symbols(k));
                imag_part = imag(symbols(k));
                
                % EXACT MATCH to two_bit_gray_map: [00 +3, 01 +1, 10 -3, 11 -1]
                % In-phase bits (first 2 bits)
                if real_part > 2
                    bits(4*k-3) = 0; bits(4*k-2) = 0; % +3 -> 00
                elseif real_part > 0
                    bits(4*k-3) = 0; bits(4*k-2) = 1; % +1 -> 01
                elseif real_part > -2
                    bits(4*k-3) = 1; bits(4*k-2) = 1; % -1 -> 11
                else
                    bits(4*k-3) = 1; bits(4*k-2) = 0; % -3 -> 10
                end
                
                % Quadrature bits (last 2 bits)
                if imag_part > 2
                    bits(4*k-1) = 0; bits(4*k) = 0; % +3 -> 00
                elseif imag_part > 0
                    bits(4*k-1) = 0; bits(4*k) = 1; % +1 -> 01
                elseif imag_part > -2
                    bits(4*k-1) = 1; bits(4*k) = 1; % -1 -> 11
                else
                    bits(4*k-1) = 1; bits(4*k) = 0; % -3 -> 10
                end
            end
            
        case '64QAM'
            % 64QAM demodulation - remove normalization first
            symbols = symbols * sqrt(42);
            
            bits = zeros(6 * numel(symbols), 1);
            for k = 1:numel(symbols)
                real_part = real(symbols(k));
                imag_part = imag(symbols(k));
                
                % Correct 3-bit Gray code mapping for 8-PAM
                % Mapping: [+7, +5, +1, +3, -1, -3, -5, -7] -> [000, 001, 011, 010, 110, 111, 101, 100]
                
                % In-phase bits (first 3 bits)
                if real_part > 6
                    bits(6*k-5) = 0; bits(6*k-4) = 0; bits(6*k-3) = 0; % +7 -> 000
                elseif real_part > 4
                    bits(6*k-5) = 0; bits(6*k-4) = 0; bits(6*k-3) = 1; % +5 -> 001
                elseif real_part > 2
                    bits(6*k-5) = 0; bits(6*k-4) = 1; bits(6*k-3) = 1; % +3 -> 011
                elseif real_part > 0
                    bits(6*k-5) = 0; bits(6*k-4) = 1; bits(6*k-3) = 0; % +1 -> 010
                elseif real_part > -2
                    bits(6*k-5) = 1; bits(6*k-4) = 1; bits(6*k-3) = 0; % -1 -> 110
                elseif real_part > -4
                    bits(6*k-5) = 1; bits(6*k-4) = 1; bits(6*k-3) = 1; % -3 -> 111
                elseif real_part > -6
                    bits(6*k-5) = 1; bits(6*k-4) = 0; bits(6*k-3) = 1; % -5 -> 101
                else
                    bits(6*k-5) = 1; bits(6*k-4) = 0; bits(6*k-3) = 0; % -7 -> 100
                end
                
                % Quadrature bits (last 3 bits)
                if imag_part > 6
                    bits(6*k-2) = 0; bits(6*k-1) = 0; bits(6*k) = 0; % +7 -> 000
                elseif imag_part > 4
                    bits(6*k-2) = 0; bits(6*k-1) = 0; bits(6*k) = 1; % +5 -> 001
                elseif imag_part > 2
                    bits(6*k-2) = 0; bits(6*k-1) = 1; bits(6*k) = 1; % +3 -> 011
                elseif imag_part > 0
                    bits(6*k-2) = 0; bits(6*k-1) = 1; bits(6*k) = 0; % +1 -> 010
                elseif imag_part > -2
                    bits(6*k-2) = 1; bits(6*k-1) = 1; bits(6*k) = 0; % -1 -> 110
                elseif imag_part > -4
                    bits(6*k-2) = 1; bits(6*k-1) = 1; bits(6*k) = 1; % -3 -> 111
                elseif imag_part > -6
                    bits(6*k-2) = 1; bits(6*k-1) = 0; bits(6*k) = 1; % -5 -> 101
                else
                    bits(6*k-2) = 1; bits(6*k-1) = 0; bits(6*k) = 0; % -7 -> 100
                end
            end        
        otherwise
            error('Unsupported modulation: %s', modulation);
    end
end