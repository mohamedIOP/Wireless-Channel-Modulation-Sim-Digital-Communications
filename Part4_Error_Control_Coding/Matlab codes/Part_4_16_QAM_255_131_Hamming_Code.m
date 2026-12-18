%% Part 4 - 16QAM and QPSK with a BCH (255,131) code over AWGN
clear; clc; close all;

n = 255;  k = 131;  t = 18;  R = k/n;      % BCH(255,131): corrects t = 18 errors, dmin = 37
nblk = 2000;                                % number of blocks (multiple of 4). Use 10000 for the final run

enc = comm.BCHEncoder(n, k);
dec = comm.BCHDecoder(n, k);

% Sweep ranges (Eb/N0 refers to energy per INFORMATION bit)
EbN0_dB16 = 0:1:10;   BER16 = zeros(size(EbN0_dB16));
EbN0_dB4  = 0:1:7;    BER4  = zeros(size(EbN0_dB4));

%% Information bits and encoding (one stream, block after block)
msg  = randi([0 1], k*nblk, 1);             % column of information bits
code = enc(msg);                            % column of coded bits (255*nblk)
bits = double(code).';                      % row stream of coded bits

%% ---------------- 16QAM + BCH ----------------
B  = reshape(bits, 4, []);                  % 4 bits per symbol (Gray, as in Part 1)
tx = ((2*B(1,:)-1).*(3-2*B(2,:))) + 1j*((2*B(3,:)-1).*(3-2*B(4,:)));
Ec = 2.5;                                   % energy per coded bit (Es = 10, 4 bits/symbol)

tic;
for i = 1:length(EbN0_dB16)
    EbN0  = 10^(EbN0_dB16(i)/10);
    Eb    = Ec/R;                           % energy per information bit
    N0    = Eb/EbN0;
    sigma = sqrt(N0/2);

    rx = tx + sigma*(randn(size(tx)) + 1j*randn(size(tx)));

    Bh = [ real(rx) > 0;                    % hard decisions
           abs(real(rx)) < 2;
           imag(rx) > 0;
           abs(imag(rx)) < 2 ];

    msg_hat  = dec(double(Bh(:)));          % decode all blocks at once
    BER16(i) = mean(double(msg_hat) ~= msg);
    fprintf('16QAM  Eb/N0 = %4.1f dB   BER = %.3e   (%.0f s)\n', EbN0_dB16(i), BER16(i), toc);
end

%% ---------------- QPSK + BCH ----------------
B  = reshape(bits, 2, []);                  % 2 bits per symbol
tx = (2*B(1,:)-1) + 1j*(2*B(2,:)-1);
Ec = 1;                                     % energy per coded bit (Es = 2, 2 bits/symbol)

for i = 1:length(EbN0_dB4)
    EbN0  = 10^(EbN0_dB4(i)/10);
    Eb    = Ec/R;
    N0    = Eb/EbN0;
    sigma = sqrt(N0/2);

    rx = tx + sigma*(randn(size(tx)) + 1j*randn(size(tx)));

    Bh = [ real(rx) > 0;
           imag(rx) > 0 ];

    msg_hat = dec(double(Bh(:)));
    BER4(i) = mean(double(msg_hat) ~= msg);
    fprintf('QPSK   Eb/N0 = %4.1f dB   BER = %.3e   (%.0f s)\n', EbN0_dB4(i), BER4(i), toc);
end

%% ---------------- Uncoded references ----------------
unc16 = 0.75*qfunc(sqrt(0.8*10.^(EbN0_dB16/10)));   % uncoded 16QAM (Gray)
unc4  = qfunc(sqrt(2*10.^(EbN0_dB4/10)));            % uncoded QPSK

%% ---------------- Analytic coded BER (bounded-distance decoding) ----------------
% Block fails when more than t coded bits are in error; then the information
% bits keep roughly the same error fraction as the coded bits (j/n per block).
j = (t+1):n;
logC  = gammaln(n+1) - gammaln(j+1) - gammaln(n-j+1);
bchber = @(p) sum( (j/n) .* exp(logC + j*log(p) + (n-j)*log(1-p)) );

th16 = zeros(size(EbN0_dB16));
for i = 1:length(EbN0_dB16)
    s = sqrt((2.5/R)/10^(EbN0_dB16(i)/10)/2);               % sigma per axis
    p = 0.25*(3*qfunc(1/s) + 2*qfunc(3/s) - qfunc(5/s));    % average coded-bit error probability
    th16(i) = bchber(p);
end

th4 = zeros(size(EbN0_dB4));
for i = 1:length(EbN0_dB4)
    p = qfunc(sqrt(2*R*10^(EbN0_dB4(i)/10)));
    th4(i) = bchber(p);
end

%% ---------------- Plot ----------------
figure;
semilogy(EbN0_dB16, BER16, 'bo-', EbN0_dB16, th16, 'b--', EbN0_dB16, unc16, 'bs:', ...
         EbN0_dB4,  BER4,  'r^-', EbN0_dB4,  th4,  'r--', EbN0_dB4,  unc4,  'rd:');
grid on; ylim([1e-6 1]);
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('16QAM + BCH sim', '16QAM + BCH analytic', '16QAM uncoded', ...
       'QPSK + BCH sim',  'QPSK + BCH analytic',  'QPSK uncoded', 'Location', 'southwest');
title('BCH (255,131) with 16QAM and QPSK');