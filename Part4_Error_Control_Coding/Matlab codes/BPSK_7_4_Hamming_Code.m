n = 7;  k = 4;  R = k/n;
N = 4e6;                                   % information bits (multiple of 4)
msg  = randi([0 1], N, 1);                 % column vector
code = encode(msg, n, k, 'hamming/binary');% N*7/4 coded bits
tx   = 2*code - 1;                         % BPSK, Ec = 1

EbN0_dB = 0:1:10;
BER_coded = zeros(size(EbN0_dB));

for i = 1:length(EbN0_dB)
    EbN0 = 10^(EbN0_dB(i)/10);
    Eb   = 1/R;                            % energy per information bit
    N0   = Eb/EbN0;
    sigma = sqrt(N0/2);

    rx = tx + sigma*randn(size(tx));
    code_hat = double(rx > 0);             % hard decision
    msg_hat  = decode(code_hat, n, k, 'hamming/binary');
    BER_coded(i) = mean(msg_hat ~= msg);   % information bits only
end

BER_uncoded = qfunc(sqrt(2*10.^(EbN0_dB/10)));

% analytic coded BER (hard decision, nearest-codeword decoding)
p = qfunc(sqrt(2*R*10.^(EbN0_dB/10)));     % coded-bit error probability
cnt = [36 76 64 48 28 4];                  % info-bit errors summed over error patterns of weight 2..7
BER_th = zeros(size(p));
for w = 2:7
    BER_th = BER_th + cnt(w-1) * p.^w .* (1-p).^(7-w);
end
BER_th = BER_th / 4;

semilogy(EbN0_dB, BER_coded, 'o-', EbN0_dB, BER_th, '--', EbN0_dB, BER_uncoded, 's-');
grid on; xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('BPSK + Hamming(7,4) sim', 'Hamming(7,4) analytic', 'BPSK uncoded');
title('BPSK with (7,4) Hamming code');