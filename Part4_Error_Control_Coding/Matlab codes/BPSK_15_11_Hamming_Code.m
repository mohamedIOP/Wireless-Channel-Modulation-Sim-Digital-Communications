n = 15;  k = 11;  R = k/n;
N = 11*400000;                              % 4.4e6 information bits (multiple of 11)
msg  = randi([0 1], N, 1);
code = encode(msg, n, k, 'hamming/binary');
tx   = 2*code - 1;                          % BPSK, Ec = 1

EbN0_dB = 0:1:9;
BER_coded = zeros(size(EbN0_dB));

for i = 1:length(EbN0_dB)
    EbN0 = 10^(EbN0_dB(i)/10);
    Eb   = 1/R;
    N0   = Eb/EbN0;
    sigma = sqrt(N0/2);

    rx = tx + sigma*randn(size(tx));
    code_hat = double(rx > 0);
    msg_hat  = decode(code_hat, n, k, 'hamming/binary');
    BER_coded(i) = mean(msg_hat ~= msg);
end

BER_uncoded = qfunc(sqrt(2*10.^(EbN0_dB/10)));

% analytic coded BER: info-bit errors summed over error patterns of weight 2..15
cnt = [231 1309 4312 11396 23023 33737 37048 32032 21637 10703 3696 924 165 11];
p = qfunc(sqrt(2*R*10.^(EbN0_dB/10)));
BER_th = zeros(size(p));
for w = 2:15
    BER_th = BER_th + cnt(w-1) * p.^w .* (1-p).^(n-w);
end
BER_th = BER_th / k;

semilogy(EbN0_dB, BER_coded, 'o-', EbN0_dB, BER_th, '--', EbN0_dB, BER_uncoded, 's-');
grid on; xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('BPSK + Hamming(15,11) sim', 'Hamming(15,11) analytic', 'BPSK uncoded');
title('BPSK with (15,11) Hamming code');