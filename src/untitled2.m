clc; clear; close all;

% Input sequence
n = 0:7;
b = [1 0 0 1 1 1 0 0];   % input binary data

%% ============================================================
% 1) Duobinary Coding with Precoder
% ============================================================
figure
subplot(5,1,1);
stairs(n,b); axis([0 7 -1.5 1.5]);
title('Input binary data');

% Precoder
a(1) = xor(1,b(1));
a_p(1) = 2*a(1)-1;   % Map 0->-1, 1->+1
for k = 2:length(b)
    a(k) = xor(a(k-1), b(k));
    a_p(k) = 2*a(k)-1;
end
a = a'; a_p = a_p';

subplot(5,1,2); stairs(n,a); axis([0 7 -1.5 1.5]);
title('Precoded binary sequence a');

subplot(5,1,3); stairs(n,a_p); axis([0 7 -1.5 1.5]);
title('Precoded sequence a in volts');

% Duobinary encoding
c(1) = 1 + a_p(1);
for k = 2:length(a)
    c(k) = a_p(k-1) + a_p(k);
end
c = c';

subplot(5,1,4); stairs(n,c); axis([0 7 -2.5 2.5]);
title('Duobinary encoded output (with precoder)');

% Decode
for k = 1:length(c)
    if abs(c(k)) > 1
        b_r(k) = 0;
    else
        b_r(k) = 1;
    end
end
b_r = b_r';

subplot(5,1,5); stairs(n,b_r); axis([0 7 -1.5 1.5]);
title('Decoded output');

%% ============================================================
% 2) Duobinary Coding with Precoder + Errors
% ============================================================
c_err = c;
error_positions = [3 5];   % introduce errors
c_err(error_positions) = -c_err(error_positions);

figure
subplot(3,1,1); stairs(n,c); axis([0 7 -2.5 2.5]);
title('Original Duobinary sequence (with precoder)');
subplot(3,1,2); stairs(n,c_err); axis([0 7 -2.5 2.5]);
title('Duobinary with errors introduced');
% Decode erroneous sequence
for k = 1:length(c_err)
    if abs(c_err(k)) > 1
        b_err(k) = 0;
    else
        b_err(k) = 1;
    end
end
b_err = b_err';
subplot(3,1,3); stairs(n,b_err); axis([0 7 -1.5 1.5]);
title('Decoded output after errors');

%% ============================================================
% 3) Duobinary Coding without Precoder
% ============================================================
a = b;               % No precoder
a_p = 2*a-1;         % Map to ±1

figure
subplot(4,1,1); stairs(n,b); axis([0 7 -1.5 1.5]);
title('Input binary data');
subplot(4,1,2); stairs(n,a); axis([0 7 -1.5 1.5]);
title('Binary sequence a (no precoder)');
subplot(4,1,3); stairs(n,a_p); axis([0 7 -1.5 1.5]);
title('Mapped voltages');

c(1) = 1 + a_p(1);
for k = 2:length(a)
    c(k) = a_p(k-1) + a_p(k);
end
c = c';
subplot(4,1,4); stairs(n,c); axis([0 7 -2.5 2.5]);
title('Duobinary encoded output (no precoder)');

%% ============================================================
% 4) Duobinary Coding without Precoder + Errors
% ============================================================
c_err = c;
error_positions = [2 6];
c_err(error_positions) = -c_err(error_positions);

figure
subplot(2,1,1); stairs(n,c); axis([0 7 -2.5 2.5]);
title('Duobinary encoded output (no precoder)');
subplot(2,1,2); stairs(n,c_err); axis([0 7 -2.5 2.5]);
title('Duobinary with errors (no precoder)');

%% ============================================================
% 5) Modified Duobinary Coding with Precoder
% ============================================================
% Modified means we add current and "next" sample instead of current+previous
a(1) = xor(1,b(1));
a_p(1) = 2*a(1)-1;
for k = 2:length(b)
    a(k) = xor(a(k-1), b(k));
    a_p(k) = 2*a(k)-1;
end
a = a'; a_p = a_p';

c_mod = zeros(size(a_p));
for k = 1:length(a)-1
    c_mod(k) = a_p(k) + a_p(k+1);
end

figure
subplot(3,1,1); stairs(n,a_p); axis([0 7 -1.5 1.5]);
title('Precoded sequence in volts');
subplot(3,1,2); stairs(n,c_mod); axis([0 7 -2.5 2.5]);
title('Modified duobinary encoded output (with precoder)');
subplot(3,1,3); stairs(n,b); axis([0 7 -1.5 1.5]);
title('Original binary sequence');

%% ============================================================
% 6) Modified Duobinary Coding with Precoder + Errors
% ============================================================
c_mod_err = c_mod;
error_positions = [4 7];
c_mod_err(error_positions) = -c_mod_err(error_positions);

figure
subplot(2,1,1); stairs(n,c_mod); axis([0 7 -2.5 2.5]);
title('Modified duobinary (with precoder)');
subplot(2,1,2); stairs(n,c_mod_err); axis([0 7 -2.5 2.5]);
title('Modified duobinary with errors');

%% ============================================================
% 7) Modified Duobinary Coding without Precoder
% ============================================================
a = b;
a_p = 2*a-1;

c_mod = zeros(size(a_p));
for k = 1:length(a)-1
    c_mod(k) = a_p(k) + a_p(k+1);
end

figure
subplot(3,1,1); stairs(n,a_p); axis([0 7 -1.5 1.5]);
title('Mapped voltages (no precoder)');
subplot(3,1,2); stairs(n,c_mod); axis([0 7 -2.5 2.5]);
title('Modified duobinary encoded output (no precoder)');
subplot(3,1,3); stairs(n,b); axis([0 7 -1.5 1.5]);
title('Original binary sequence');

%% ============================================================
% 8) Modified Duobinary Coding without Precoder + Errors
% ============================================================
c_mod_err = c_mod;
error_positions = [1 5];
c_mod_err(error_positions) = -c_mod_err(error_positions);

figure
subplot(2,1,1); stairs(n,c_mod); axis([0 7 -2.5 2.5]);
title('Modified duobinary (no precoder)');
subplot(2,1,2); stairs(n,c_mod_err); axis([0 7 -2.5 2.5]);
title('Modified duobinary with errors (no precoder)');
