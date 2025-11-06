function symbols = bits2symbols(bits, modulation)
% bits: column vector of 0/1
% modulation: 'BPSK','QPSK','16QAM','64QAM'

bits = bits(:);
modType = upper(modulation);   % <- renamed

switch modType
    case 'BPSK'
        % 1 bit -> ±1 (real)
        symbols = 2*bits - 1;
        symbols = complex(symbols, 0);

    case 'QPSK'
        bps = 2;
        % pad if needed
        remBits = mod(length(bits), bps);
        if remBits~=0
            bits = [bits; zeros(bps-remBits,1)];
        end
        B = reshape(bits, bps, []).';
        I = 1 - 2*B(:,1);
        Q = 1 - 2*B(:,2);
        symbols = (I + 1j*Q)/sqrt(2);

    case '16QAM'
        bps = 4;
        remBits = mod(length(bits), bps);
        if remBits~=0, bits = [bits; zeros(bps-remBits,1)]; end
        B = reshape(bits, bps, []).';
        I_bits = B(:,1:2);
        Q_bits = B(:,3:4);
        I = two_bit_gray_map(I_bits);
        Q = two_bit_gray_map(Q_bits);
        symbols = (I + 1j*Q)/sqrt(10); % normalize average energy to 1

    case '64QAM'
        bps = 6;
        remBits = mod(length(bits), bps);
        if remBits~=0, bits = [bits; zeros(bps-remBits,1)]; end
        B = reshape(bits, bps, []).';
        I_bits = B(:,1:3);
        Q_bits = B(:,4:6);
        I = three_bit_gray_map(I_bits);
        Q = three_bit_gray_map(Q_bits);
        symbols = (I + 1j*Q)/sqrt(42); % normalize average energy to 1

    otherwise
        error('Unsupported modulation: %s', modulation);
end
end
