%% ========================================================================
%  CAIRO UNIVERSITY — FACULTY OF ENGINEERING
%  Electronics & Communications Engineering Department
%  3rd Year — Digital Communications (Fall 2026/2027)
%  Complete Consolidated MATLAB Source Code — Parts 1, 2, 3, and 4
%  Total Files Included: 44 (.m scripts and modular functions)
%
%  NOTE: This file consolidates all standalone scripts and helper functions
%  from Parts 1–4 with clear section separators for reference and review.
%  To execute Parts 2 and 3 in MATLAB, save each 'function ... end' block
%  in its respective .m file/folder (Main_Blocks/, BPSK/, QPSK/, QAM16/).
%% ========================================================================


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  PART 1: SINGLE-CARRIER DIGITAL MODULATION OVER AWGN
%   Baseband BPSK, QPSK, 8-PSK, 16-QAM, Non-Gray QPSK (Fig. 3), and Coherent BFSK (BER & PSD)
%   Files in Part 1: 8
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ------------------------------------------------------------------------
%% [Part 1 - File 1/8] Part1_SingleCarrier_AWGN/Matlab Codes/BPSK.m
%% ------------------------------------------------------------------------
N = 1e6;
% Number of Bits
bits = randi([0 1], 1, N);
% Generate N random bits of values 0 and 1
tx = 2*bits - 1; % Decode them in -1 and 1

EbN0_dB = 0:1:10;                   % sweep from 0 to 10 dB
BER = zeros(size(EbN0_dB));         
% Sweep over the values of EbN0
for k = 1:length(EbN0_dB)
    EbN0 = 10^(EbN0_dB(k)/10); % Calculate it in linear not dB
    N0 = 1/EbN0; % Get N0 
    sigma = sqrt(N0/2); % Calculate standard deviation

    rx = tx + sigma*randn(1, N); % Rx bits after adding AWGN noise
    bits_hat = rx > 0; % Decode them 
    BER(k) = mean(bits_hat ~= bits); % get the BER
end

% theory
BER_theory = qfunc(sqrt(2*10.^(EbN0_dB/10))); 

semilogy(EbN0_dB, BER, 'o-', EbN0_dB, BER_theory, '--');
grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('Simulated', 'Theory');
title('BPSK over AWGN');


EbN0_bpsk = EbN0_dB;
BER_bpsk  = BER;
th_bpsk   = qfunc(sqrt(2*10.^(EbN0_dB/10)));

%% ------------------------------------------------------------------------
%% [Part 1 - File 2/8] Part1_SingleCarrier_AWGN/Matlab Codes/QPSK.m
%% ------------------------------------------------------------------------
N = 2e6;                                  % total bits (even number)
bits = randi([0 1], 1, N);
b0 = bits(1:2:end);                       % even-position bits -> I
b1 = bits(2:2:end);                       % odd-position bits  -> Q
tx = (2*b0 - 1) + 1j*(2*b1 - 1);          % complex symbols

EbN0_dB = 0:1:10; % Sweep Channel from 0 to 10 dB
BER = zeros(size(EbN0_dB)); % BER That will be calulated for each EbB0

for k = 1:length(EbN0_dB)
    EbN0 = 10^(EbN0_dB(k)/10); % Convert the dB to Linear
    sigma = sqrt(1/EbN0/2);               % Eb = 1

    n  = sigma*(randn(size(tx)) + 1j*randn(size(tx))); % Get the noise factor
    rx = tx + n; % Channel + AWGN 
    % Decoding
    b0_hat = real(rx) > 0;
    b1_hat = imag(rx) > 0;
    errors = sum(b0_hat ~= b0) + sum(b1_hat ~= b1);
    BER(k) = errors / N;
end

BER_theory = qfunc(sqrt(2*10.^(EbN0_dB/10))); % Theory
semilogy(EbN0_dB, BER, 'o-', EbN0_dB, BER_theory, '--'); grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER'); legend('Simulated','Theory');
title('QPSK over AWGN');

EbN0_qpsk = EbN0_dB; BER_qpsk = BER; th_qpsk = qfunc(sqrt(2*10.^(EbN0_dB/10)));

%% ------------------------------------------------------------------------
%% [Part 1 - File 3/8] Part1_SingleCarrier_AWGN/Matlab Codes/M_8PSK.m
%% ------------------------------------------------------------------------
N = 3e6;                                   % multiple of 3
bits = randi([0 1], 1, N);
B = reshape(bits, 3, []).';                % each row = one symbol's 3 bits
dec = B * [4; 2; 1];                       % label as number 0..7

% constellation, indexed by label decimal + 1
labels_dec = [0 1 3 2 6 7 5 4];            % 000 001 011 010 110 111 101 100
const = zeros(1, 8);
const(labels_dec + 1) = sqrt(3) * exp(1j*(0:7)*pi/4);

tx = const(dec + 1).';                     % column of complex symbols

EbN0_dB = 0:1:12;
BER = zeros(size(EbN0_dB));

for k = 1:length(EbN0_dB)
    EbN0 = 10^(EbN0_dB(k)/10);
    sigma = sqrt(1/EbN0/2);
    rx = tx + sigma*(randn(size(tx)) + 1j*randn(size(tx)));

    [~, idx] = min(abs(rx - const), [], 2);   % nearest point (N/3 x 8 distances)
    dec_hat = idx - 1;                        % back to label decimal
    B_hat = [bitget(dec_hat,3), bitget(dec_hat,2), bitget(dec_hat,1)];
    BER(k) = sum(sum(B_hat ~= B)) / N;
end

BER_theory = (2/3) * qfunc(sqrt(6*10.^(EbN0_dB/10)) * sin(pi/8));
semilogy(EbN0_dB, BER, 'o-', EbN0_dB, BER_theory, '--'); grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER'); legend('Simulated','Theory');
title('8PSK over AWGN');

EbN0_8psk = EbN0_dB; BER_8psk = BER; th_8psk = (2/3)*qfunc(sqrt(6*10.^(EbN0_dB/10))*sin(pi/8));

%% ------------------------------------------------------------------------
%% [Part 1 - File 4/8] Part1_SingleCarrier_AWGN/Matlab Codes/M_16QAM.m
%% ------------------------------------------------------------------------
N = 4e6;                                    % multiple of 4
bits = randi([0 1], 1, N);
B = reshape(bits, 4, []);                   % each column = one symbol

I = (2*B(1,:) - 1) .* (3 - 2*B(2,:));       % levels -3 -1 +1 +3
Q = (2*B(3,:) - 1) .* (3 - 2*B(4,:));
tx = I + 1j*Q;

Eb = 2.5;
EbN0_dB = 0:1:14;
BER = zeros(size(EbN0_dB));

for k = 1:length(EbN0_dB)
    EbN0  = 10^(EbN0_dB(k)/10);
    sigma = sqrt(Eb/EbN0/2);
    rx = tx + sigma*(randn(size(tx)) + 1j*randn(size(tx)));

    B_hat = [ real(rx) > 0;
              abs(real(rx)) < 2;
              imag(rx) > 0;
              abs(imag(rx)) < 2 ];
    BER(k) = sum(sum(B_hat ~= B)) / N;
end

BER_theory = (3/4) * qfunc(sqrt(0.8 * 10.^(EbN0_dB/10)));
semilogy(EbN0_dB, BER, 'o-', EbN0_dB, BER_theory, '--'); grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER'); legend('Simulated','Theory');
title('16QAM over AWGN');

EbN0_16qam = EbN0_dB; BER_16qam = BER; th_16qam = (3/4)*qfunc(sqrt(0.8*10.^(EbN0_dB/10)));

%% ------------------------------------------------------------------------
%% [Part 1 - File 5/8] Part1_SingleCarrier_AWGN/Matlab Codes/AWGN_Modulations.m
%% ------------------------------------------------------------------------
figure;
semilogy(EbN0_bpsk,  BER_bpsk,  'bo-', ...
         EbN0_qpsk,  BER_qpsk,  'gs-', ...
         EbN0_8psk,  BER_8psk,  'r^-', ...
         EbN0_16qam, BER_16qam, 'mv-'); hold on;
semilogy(EbN0_bpsk,  th_bpsk,  'b--', ...
         EbN0_qpsk,  th_qpsk,  'g--', ...
         EbN0_8psk,  th_8psk,  'r--', ...
         EbN0_16qam, th_16qam, 'm--');
grid on; ylim([1e-5 1]);
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('BPSK sim','QPSK sim','8PSK sim','16QAM sim', ...
       'BPSK theory','QPSK theory','8PSK theory','16QAM theory');
title('BER vs Eb/N0 over AWGN');

%% ------------------------------------------------------------------------
%% [Part 1 - File 6/8] Part1_SingleCarrier_AWGN/Matlab Codes/QPSK_Bad_Coding.m
%% ------------------------------------------------------------------------
N = 2e6;                                   % even number of bits
bits = randi([0 1], 1, N);
b0 = bits(1:2:end);
b1 = bits(2:2:end);

% Figure 2 (Gray): b0 -> I, b1 -> Q
tx2 = (2*b0 - 1) + 1j*(2*b1 - 1);

% Figure 3: I from b0, Q from b0 XOR b1
tx3 = (2*b0 - 1) + 1j*(2*xor(b0,b1) - 1);

EbN0_dB = 0:1:10;
BER2 = zeros(size(EbN0_dB));
BER3 = zeros(size(EbN0_dB));

for k = 1:length(EbN0_dB)
    EbN0  = 10^(EbN0_dB(k)/10);
    sigma = sqrt(1/EbN0/2);                % Eb = 1
    n = sigma*(randn(size(tx2)) + 1j*randn(size(tx2)));   % same noise for both

    % Figure 2 receiver
    rx = tx2 + n;
    b0_hat = real(rx) > 0;
    b1_hat = imag(rx) > 0;
    BER2(k) = (sum(b0_hat ~= b0) + sum(b1_hat ~= b1)) / N;

    % Figure 3 receiver
    rx = tx3 + n;
    b0_hat = real(rx) > 0;
    q_hat  = imag(rx) > 0;
    b1_hat = xor(b0_hat, q_hat);           % undo the XOR
    BER3(k) = (sum(b0_hat ~= b0) + sum(b1_hat ~= b1)) / N;
end

p = qfunc(sqrt(2*10.^(EbN0_dB/10)));
th2 = p;
th3 = 1.5*p - p.^2;

figure;
semilogy(EbN0_dB, BER2, 'bo-', EbN0_dB, BER3, 'rs-'); hold on;
semilogy(EbN0_dB, th2, 'b--', EbN0_dB, th3, 'r--');
grid on; ylim([1e-6 1]);
xlabel('Eb/N0 (dB)'); ylabel('BER');
legend('QPSK Fig.2 (Gray) sim','QPSK Fig.3 sim', ...
       'Fig.2 theory','Fig.3 theory');
title('QPSK: Gray labeling vs Figure 3 labeling');

%% ------------------------------------------------------------------------
%% [Part 1 - File 7/8] Part1_SingleCarrier_AWGN/Matlab Codes/BFSK.m
%% ------------------------------------------------------------------------
N = 2e6;
bits = randi([0 1], 1, N);
Eb = 1;
s1 = sqrt(Eb)*(bits==0);           % first coordinate
s2 = sqrt(Eb)*(bits==1);           % second coordinate

EbN0_dB = 0:1:12;
BER = zeros(size(EbN0_dB));

for k = 1:length(EbN0_dB)
    EbN0  = 10^(EbN0_dB(k)/10);
    sigma = sqrt(Eb/EbN0/2);
    r1 = s1 + sigma*randn(1,N);
    r2 = s2 + sigma*randn(1,N);
    bits_hat = r2 > r1;            % pick the bigger one
    BER(k) = mean(bits_hat ~= bits);
end

th = qfunc(sqrt(10.^(EbN0_dB/10)));   % coherent BFSK: Q(sqrt(Eb/N0))
semilogy(EbN0_dB, BER, 'o-', EbN0_dB, th, '--'); grid on; ylim([1e-6 1]);
xlabel('Eb/N0 (dB)'); ylabel('BER'); legend('Simulated','Theory');
title('BFSK over AWGN');

%% ------------------------------------------------------------------------
%% [Part 1 - File 8/8] Part1_SingleCarrier_AWGN/Matlab Codes/BFSK_PSD.m
%% ------------------------------------------------------------------------
Tb  = 1;  Eb = 1;
sps = 16;                          % samples per bit
Ts  = Tb/sps;                      % sample period
Nb  = 2e4;                         % number of bits
bits = randi([0 1], 1, Nb);

t = (0:sps-1)*Ts;                  % time within one bit
s0 = sqrt(2*Eb/Tb) * exp(-1j*pi*t/Tb);   % bit 0: -1/(2Tb)
s1 = sqrt(2*Eb/Tb) * exp(+1j*pi*t/Tb);   % bit 1: +1/(2Tb)

x = zeros(1, Nb*sps);
for k = 1:Nb
    if bits(k) == 0, seg = s0; else, seg = s1; end
    x((k-1)*sps+1 : k*sps) = seg * (-1)^(k-1);   % global-time carrier phase
end

Fs = 1/Ts;                         % = sps/Tb
[Pxx, f] = pwelch(x, hann(1024), 512, 2048, Fs, 'centered');

figure;
plot(f*Tb, 10*log10(Pxx)); grid on;
xlim([-4 4]);
xlabel('Frequency \times T_b'); ylabel('PSD (dB/Hz)');
title('PSD of baseband BFSK');


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  PART 2: SINGLE-CARRIER TRANSMISSION OVER RAYLEIGH FLAT FADING
%   Passband Time-Domain Waveform Simulation, Channel Inversion, BER & Constellations (BPSK, QPSK, 16-QAM)
%   Files in Part 2: 18
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ------------------------------------------------------------------------
%% [Part 2 - File 1/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/sim_params.m
%% ------------------------------------------------------------------------
function P = sim_params()
% Common simulation parameters (time-domain, passband simulation of Fig. 1).
%   T   : symbol duration (T = Tb for BPSK). Time is normalised, T = 1 s.
%   fc  : carrier frequency, chosen so that there is an INTEGER number of
%         carrier cycles inside one symbol (makes the correlator exact).
%   Ns  : number of time samples per symbol (oversampling).
%   phi_I(t) =  sqrt(2/T)*cos(2*pi*fc*t)   <- the carrier phi(t) of Fig. 1
%   phi_Q(t) = -sqrt(2/T)*sin(2*pi*fc*t)   <- 90-degree carrier (QPSK / 16-QAM only)
    P.T     = 1;
    P.fc    = 2/P.T;                         % 2 carrier cycles per symbol
    P.Ns    = 16;                            % samples per symbol (must be even)
    P.dt    = P.T/P.Ns;                      % sampling interval
    P.fs    = 1/P.dt;                        % sampling frequency
    P.t     = (0:P.Ns-1).' * P.dt;           % time axis of ONE symbol interval [0,T)
    P.cos   = cos(2*pi*P.fc*P.t);            % cos(2*pi*fc*t)
    P.sin   = sin(2*pi*P.fc*P.t);            % sin(2*pi*fc*t)
    P.phi_I =  sqrt(2/P.T) * P.cos;          % phi(t) of Fig. 1
    P.phi_Q = -sqrt(2/P.T) * P.sin;          % quadrature carrier
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 2/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/carrier_modulator.m
%% ------------------------------------------------------------------------
function s = carrier_modulator(x, P)
% FIGURE BLOCK: multiplier "x" with phi(t) at the TRANSMITTER.
% Every symbol x_k multiplies the carrier during its symbol interval:
%   s(t) = real(x_k)*phi_I(t) + imag(x_k)*phi_Q(t)
% For BPSK x_k is real, so s(t) = x_k*phi(t) exactly as in Fig. 1.
% Output: Ns x N matrix, column k = samples of the k-th symbol interval.
    s = P.phi_I * real(x) + P.phi_Q * imag(x);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 3/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/analytic_signal.m
%% ------------------------------------------------------------------------
function A = analytic_signal(S)
% Analytic signal (signal + j*Hilbert transform) of every column of S.
% Used to apply a COMPLEX gain h = hr + j*hi to a real passband signal
% (in the channel block h(t) and in the Channel Inversion block).
% Each column is one symbol interval, containing an integer number of carrier
% cycles, so the result is exact for the carrier.
    Ns = size(S,1);
    F  = fft(S, [], 1);
    H  = zeros(Ns,1);
    H(1) = 1;  H(Ns/2+1) = 1;  H(2:Ns/2) = 2;   % keep DC/Nyquist, double positive freqs
    A  = ifft(F .* H, [], 1);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 4/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/rayleigh_channel.m
%% ------------------------------------------------------------------------
function [r, h] = rayleigh_channel(s, P)
% FIGURE BLOCK: h(t) = (hr + j*hi)*delta(t)   (Rayleigh flat fading)
%   hr, hi ~ N(0, 1/2)  ->  amplitude Ah Rayleigh, phase thetah uniform [0,2*pi)
% The channel is flat (delta) and constant during one symbol, independent
% from symbol to symbol.  The complex gain acts on the analytic signal of the
% real passband signal:   r(t) = Re{ h * s_analytic(t) }
%   (amplitude Ah scaling + phase rotation thetah of the carrier)
    N = size(s, 2);
    h = sqrt(1/2) * (randn(1,N) + 1j*randn(1,N));
    r = real(analytic_signal(s) .* h);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 5/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/add_awgn.m
%% ------------------------------------------------------------------------
function y = add_awgn(r, No, P)
% FIGURE BLOCK: adder "Sigma" with n(t)    (y(t) = r(t) + n(t))
%   n(t) = nc(t)*cos(wc*t) - ns(t)*sin(wc*t)
% nc(t), ns(t): zero-mean Gaussian, independent.
% In the sampled simulation their per-sample variance is (No/2)*fs, which makes
% the noise at the correlator output have variance No/2 per component
% (the nc, ns variance No/2 given in the handout).
    [Ns, N] = size(r);
    sigma2  = (No/2) * P.fs;
    nc = sqrt(sigma2) * randn(Ns, N);
    ns = sqrt(sigma2) * randn(Ns, N);
    n  = nc .* P.cos - ns .* P.sin;
    y  = r + n;
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 6/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/channel_inversion.m
%% ------------------------------------------------------------------------
function y_inv = channel_inversion(y, h)
% FIGURE BLOCK: "Channel Inversion"  (channel h known at the receiver)
% Divides the received passband signal by the complex channel gain:
%   y_inv(t) = Re{ y_analytic(t) / h }
% This undoes both the amplitude Ah and the phase thetah of the channel.
    y_inv = real(analytic_signal(y) ./ h);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 7/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/rx_carrier_multiplier.m
%% ------------------------------------------------------------------------
function [mI, mQ] = rx_carrier_multiplier(y_inv, P)
% FIGURE BLOCK: multiplier "x" with phi(t) at the RECEIVER.
%   mI(t) = y_inv(t)*phi_I(t)       <- the only branch in Fig. 1 (BPSK)
%   mQ(t) = y_inv(t)*phi_Q(t)       <- second branch, QPSK / 16-QAM only
    mI = y_inv .* P.phi_I;
    if nargout > 1
        mQ = y_inv .* P.phi_Q;
    end
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 8/18] Part2_Rayleigh_Fading/Matlab codes/Main_Blocks/integrator.m
%% ------------------------------------------------------------------------
function r = integrator(m, P)
% FIGURE BLOCK: integrator  integral from 0 to Tb of ( . ) dt
% Numerical integration over one symbol interval (sum of samples * dt).
    r = P.dt * sum(m, 1);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 9/18] Part2_Rayleigh_Fading/Matlab codes/BPSK/bpsk_encoder.m
%% ------------------------------------------------------------------------
function x = bpsk_encoder(b, Eb)
% FIGURE BLOCK: "Polar NRZ Level Encoder"   (b_k -> x_k)
%   b_k = 0 -> x_k = -sqrt(Eb),   b_k = 1 -> x_k = +sqrt(Eb)
    x = sqrt(Eb) * (2*b - 1);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 10/18] Part2_Rayleigh_Fading/Matlab codes/BPSK/bpsk_decision.m
%% ------------------------------------------------------------------------
function bhat = bpsk_decision(rI)
% FIGURE BLOCK: "Decision Device", Threshold = 0
%   rI > 0 -> bhat = 1,   rI <= 0 -> bhat = 0
    bhat = double(rI > 0);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 11/18] Part2_Rayleigh_Fading/Matlab codes/BPSK/bpsk_rayleigh.m
%% ------------------------------------------------------------------------
%% Project Part 2 - Block 1: BPSK over Rayleigh flat fading  (Fig. 1 of the handout)
%  Every line is tagged with the block of Fig. 1 that it implements:
%  b_k -> [Polar NRZ Level Encoder] -> x_k -> [x phi(t)] -> [h(t)] -> [Sigma + n(t)]
%      -> y_k -> [Channel Inversion] -> [x phi(t)] -> [integral 0..Tb] -> [Decision Device] -> bhat_k
clear; clc; close all;
rng(1);

%% Parameters
P       = sim_params();              % carrier phi(t), Tb, fc, samples per bit
Eb      = 1;                         % energy per bit
SNR_dB  = 0:2:30;                    % SNR = Eb/No in dB
SNR_lin = 10.^(SNR_dB/10);
Nbits_total = 1e6;                   % bits per SNR point (increase for smoother high-SNR points)
Nbatch      = 1e5;                   % bits per batch (keeps memory small)
Nloop       = Nbits_total / Nbatch;
BER     = zeros(1, numel(SNR_dB));

%% Simulation
for i = 1:numel(SNR_dB)                          % g. change the noise level, repeat a.-f.
    No   = Eb / SNR_lin(i);                      % SNR = Eb/No
    nerr = 0;
    for q = 1:Nloop
        b     = randi([0 1], 1, Nbatch);         % a.  random bit stream b_k
        x     = bpsk_encoder(b, Eb);             % [Fig.1: Polar NRZ Level Encoder]  b_k -> x_k
        s     = carrier_modulator(x, P);         % [Fig.1: multiplier x phi(t)]  (transmitter)
        [r,h] = rayleigh_channel(s, P);          % [Fig.1: h(t)]  c. complex channel hr + j*hi
        y     = add_awgn(r, No, P);              % [Fig.1: Sigma, n(t)]  c./d. noise nc, ns -> y_k
        y_inv = channel_inversion(y, h);         % [Fig.1: Channel Inversion]  e. h known at Rx
        mI    = rx_carrier_multiplier(y_inv, P); % [Fig.1: multiplier x phi(t)]  (receiver)
        rI    = integrator(mI, P);               % [Fig.1: integral from 0 to Tb]
        bhat  = bpsk_decision(rI);               % [Fig.1: Decision Device, threshold = 0]
        nerr  = nerr + sum(b ~= bhat);           % count bit errors
    end
    BER(i) = nerr / Nbits_total;                 % f. BER for this SNR
    fprintf('BPSK  Eb/No = %2d dB   BER = %.3e\n', SNR_dB(i), BER(i));
end

%% Theory (Rayleigh, BPSK): Pb = 0.5*(1 - sqrt(g/(1+g)))
BER_th = 0.5 * (1 - sqrt(SNR_lin ./ (1 + SNR_lin)));
save('bpsk_results.mat', 'SNR_dB', 'BER', 'BER_th');

%% Data for the constellation plot (same chain, Eb/No = 15 dB)
Nsc = 5000;  No = Eb / 10^(15/10);
bs = randi([0 1], 1, Nsc);
xs = bpsk_encoder(bs, Eb);                       % [Polar NRZ Level Encoder]
ss = carrier_modulator(xs, P);                   % [x phi(t)] Tx
[rs, hs] = rayleigh_channel(ss, P);              % [h(t)]
ys = add_awgn(rs, No, P);                        % [Sigma + n(t)]
yi = channel_inversion(ys, hs);                  % [Channel Inversion]
[mIs, mQs] = rx_carrier_multiplier(yi, P);       % [x phi(t)] Rx
zs = integrator(mIs, P) + 1j*integrator(mQs, P); % rQ only used to draw the 2-D scatter

%% ===================== PLOTS (end of block) =====================
blue = [0 0.447 0.741];  red = [0.85 0.15 0.10];

% ---- Figure 1: BER vs Eb/No ----
figure('Name','BPSK BER','Color','w','Position',[100 100 820 580]);
semilogy(SNR_dB, BER, '-o', 'Color', blue, 'LineWidth', 2.5, ...
         'MarkerSize', 8, 'MarkerFaceColor', blue); hold on;
semilogy(SNR_dB, BER_th, '--', 'Color', red, 'LineWidth', 2.5);
grid on; ylim([1e-5 1]); xlim([min(SNR_dB) max(SNR_dB)]);
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('E_b/N_o (dB)', 'Color','k', 'FontSize',13);
ylabel('Bit Error Rate (BER)', 'Color','k', 'FontSize',13);
title('BPSK BER', 'Color','k', 'FontSize',14);
legend('Simulation', 'Theory', 'Location','southwest', ...
       'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',12);

% ---- Figure 2: constellation after correlator at 15 dB ----
figure('Name','BPSK constellation','Color','w','Position',[100 100 700 640]);
plot(real(zs), imag(zs), '.', 'Color', blue, 'MarkerSize', 9); hold on;
plot(sqrt(Eb)*[-1 1], [0 0], 'x', 'Color', red, 'MarkerSize', 14, 'LineWidth', 3);
xline(0, 'k-'); yline(0, 'k-');
axis equal; xlim([-3 3]); ylim([-3 3]); grid on;
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('I', 'Color','k', 'FontSize',13); ylabel('Q', 'Color','k', 'FontSize',13);
title('BPSK Constellation, E_b/N_o = 15 dB', 'Color','k', 'FontSize',14);
legend('Correlator output', 'Ideal symbols', 'Location','northeast', ...
       'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',11);
% Axes are zoomed: deep fades (tiny |h|) amplify the noise and throw a few points far away.

%% ------------------------------------------------------------------------
%% [Part 2 - File 12/18] Part2_Rayleigh_Fading/Matlab codes/QPSK/qpsk_mapper.m
%% ------------------------------------------------------------------------
function x = qpsk_mapper(b, Eb)
% QPSK symbol mapper (replaces the Polar NRZ Level Encoder of Fig. 1).
% Constellation of the handout (b0 b1):
%   00 -> -1-j    01 -> -1+j    11 -> +1+j    10 -> +1-j
% b0 selects the I level, b1 selects the Q level.  Es = 2*Eb, so each axis
% has amplitude sqrt(Eb).
    a = sqrt(Eb);
    B = reshape(b, 2, []);                       % row 1 = b0, row 2 = b1
    x = a * ((2*B(1,:) - 1) + 1j*(2*B(2,:) - 1));
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 13/18] Part2_Rayleigh_Fading/Matlab codes/QPSK/qpsk_decision.m
%% ------------------------------------------------------------------------
function bhat = qpsk_decision(rI, rQ)
% FIGURE BLOCK: "Decision Device" (threshold 0 on each axis), QPSK
%   b0 = (I > 0),  b1 = (Q > 0)   -> bits interleaved as b0 b1 b0 b1 ...
    Bh = zeros(2, numel(rI));
    Bh(1,:) = rI > 0;
    Bh(2,:) = rQ > 0;
    bhat = Bh(:).';
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 14/18] Part2_Rayleigh_Fading/Matlab codes/QPSK/qpsk_rayleigh.m
%% ------------------------------------------------------------------------
%% Project Part 2 - Block 2: QPSK over Rayleigh flat fading
%  Same chain as Fig. 1 (BPSK) but with TWO orthogonal carriers phi_I(t), phi_Q(t):
%  b -> [Mapper] -> x=I+jQ -> [x phi(t)] -> [h(t)] -> [Sigma + n(t)] -> [Channel Inversion]
%     -> [x phi_I, x phi_Q] -> [integral 0..T] x2 -> [Decision Device] -> bhat
%  Constellation (b0b1): 00 -> -1-j, 01 -> -1+j, 11 -> +1+j, 10 -> +1-j
clear; clc; close all;
rng(2);

%% Parameters
P       = sim_params();
Eb      = 1;
SNR_dB  = 0:2:30;
SNR_lin = 10.^(SNR_dB/10);
Nbits_total = 1e6;                   % must be even
Nbatch      = 1e5;                   % must be even
Nloop       = Nbits_total / Nbatch;
BER     = zeros(1, numel(SNR_dB));

%% Simulation
for i = 1:numel(SNR_dB)                          % g. change the noise level
    No   = Eb / SNR_lin(i);                      % SNR = Eb/No
    nerr = 0;
    for q = 1:Nloop
        b     = randi([0 1], 1, Nbatch);         % a.  random bit stream b_k
        x     = qpsk_mapper(b, Eb);              % [Fig.1: Level Encoder] -> QPSK symbols (2 bits/symbol)
        s     = carrier_modulator(x, P);         % [Fig.1: multiplier x phi(t)] I and Q carriers (Tx)
        [r,h] = rayleigh_channel(s, P);          % [Fig.1: h(t)]  complex channel hr + j*hi
        y     = add_awgn(r, No, P);              % [Fig.1: Sigma, n(t)]  noise nc, ns
        y_inv = channel_inversion(y, h);         % [Fig.1: Channel Inversion]  h known at Rx
        [mI,mQ] = rx_carrier_multiplier(y_inv, P);% [Fig.1: multiplier x phi(t)] I and Q branches (Rx)
        rI    = integrator(mI, P);               % [Fig.1: integral 0..T]  I branch
        rQ    = integrator(mQ, P);               % [Fig.1: integral 0..T]  Q branch
        bhat  = qpsk_decision(rI, rQ);           % [Fig.1: Decision Device, threshold 0 on each axis]
        nerr  = nerr + sum(b ~= bhat);
    end
    BER(i) = nerr / Nbits_total;                 % f. BER
    fprintf('QPSK  Eb/No = %2d dB   BER = %.3e\n', SNR_dB(i), BER(i));
end

%% Theory (Rayleigh, QPSK Gray): same BER vs Eb/No as BPSK
BER_th = 0.5 * (1 - sqrt(SNR_lin ./ (1 + SNR_lin)));
save('qpsk_results.mat', 'SNR_dB', 'BER', 'BER_th');

%% Data for the constellation plot (same chain, Eb/No = 15 dB)
Nsc = 5000;  No = Eb / 10^(15/10);
bs = randi([0 1], 1, 2*Nsc);
xs = qpsk_mapper(bs, Eb);                        % [Level Encoder]
ss = carrier_modulator(xs, P);                   % [x phi(t)] Tx
[rs, hs] = rayleigh_channel(ss, P);              % [h(t)]
ys = add_awgn(rs, No, P);                        % [Sigma + n(t)]
yi = channel_inversion(ys, hs);                  % [Channel Inversion]
[mIs, mQs] = rx_carrier_multiplier(yi, P);       % [x phi(t)] Rx
zs = integrator(mIs, P) + 1j*integrator(mQs, P); % [integrators]

%% ===================== PLOTS (end of block) =====================
blue = [0 0.447 0.741];  red = [0.85 0.15 0.10];
a = sqrt(Eb);

% ---- Figure 1: BER vs Eb/No ----
figure('Name','QPSK BER','Color','w','Position',[100 100 820 580]);
semilogy(SNR_dB, BER, '-s', 'Color', red, 'LineWidth', 2.5, ...
         'MarkerSize', 8, 'MarkerFaceColor', red); hold on;
semilogy(SNR_dB, BER_th, '--', 'Color', blue, 'LineWidth', 2.5);
grid on; ylim([1e-5 1]); xlim([min(SNR_dB) max(SNR_dB)]);
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('E_b/N_o (dB)', 'Color','k', 'FontSize',13);
ylabel('Bit Error Rate (BER)', 'Color','k', 'FontSize',13);
title('QPSK BER', 'Color','k', 'FontSize',14);
legend('Simulation', 'Theory', 'Location','southwest', ...
       'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',12);

% ---- Figure 2: constellation after correlators at 15 dB ----
figure('Name','QPSK constellation','Color','w','Position',[100 100 700 640]);
plot(real(zs), imag(zs), '.', 'Color', blue, 'MarkerSize', 9); hold on;
xi = a * [-1-1j, -1+1j, 1+1j, 1-1j];
plot(real(xi), imag(xi), 'x', 'Color', red, 'MarkerSize', 14, 'LineWidth', 3);
xline(0, 'k-'); yline(0, 'k-');
axis equal; xlim([-3 3]); ylim([-3 3]); grid on;
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('I', 'Color','k', 'FontSize',13); ylabel('Q', 'Color','k', 'FontSize',13);
title('QPSK Constellation, E_b/N_o = 15 dB', 'Color','k', 'FontSize',14);
legend('Correlator output', 'Ideal symbols', 'Location','northeast', ...
       'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',11);

%% ------------------------------------------------------------------------
%% [Part 2 - File 15/18] Part2_Rayleigh_Fading/Matlab codes/QAM16/qam16_mapper.m
%% ------------------------------------------------------------------------
function x = qam16_mapper(b, Eb)
% 16-QAM symbol mapper (replaces the Polar NRZ Level Encoder of Fig. 1).
% Constellation of the handout (b0 b1 b2 b3):
%   b0b1 -> I level, b2b3 -> Q level, both Gray coded:
%   00 -> -3,  01 -> -1,  11 -> +1,  10 -> +3
% Average Es = 10*a^2 = 4*Eb  ->  a = sqrt(Eb/2.5)
    a = sqrt(Eb/2.5);
    B = reshape(b, 4, []);                       % rows = b0 b1 b2 b3
    I = (2*B(1,:) - 1) .* (3 - 2*B(2,:));
    Q = (2*B(3,:) - 1) .* (3 - 2*B(4,:));
    x = a * (I + 1j*Q);
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 16/18] Part2_Rayleigh_Fading/Matlab codes/QAM16/qam16_decision.m
%% ------------------------------------------------------------------------
function bhat = qam16_decision(rI, rQ, Eb)
% FIGURE BLOCK: "Decision Device", 16-QAM (thresholds 0, +-2a)
% After normalising by a the levels are -3,-1,+1,+3, decision thresholds -2,0,+2.
%   b0 = sign(I),  b1 = (|I| < 2)   (inner/outer level)
%   b2 = sign(Q),  b3 = (|Q| < 2)
    a  = sqrt(Eb/2.5);
    I  = rI / a;   Q = rQ / a;
    Bh = zeros(4, numel(rI));
    Bh(1,:) = I > 0;
    Bh(2,:) = abs(I) < 2;
    Bh(3,:) = Q > 0;
    Bh(4,:) = abs(Q) < 2;
    bhat = Bh(:).';
end

%% ------------------------------------------------------------------------
%% [Part 2 - File 17/18] Part2_Rayleigh_Fading/Matlab codes/QAM16/qam16_rayleigh.m
%% ------------------------------------------------------------------------
%% Project Part 2 - Block 3: 16-QAM over Rayleigh flat fading
%  Same chain as Fig. 1 (BPSK) but with TWO orthogonal carriers phi_I(t), phi_Q(t):
%  b -> [Mapper] -> x=I+jQ -> [x phi(t)] -> [h(t)] -> [Sigma + n(t)] -> [Channel Inversion]
%     -> [x phi_I, x phi_Q] -> [integral 0..T] x2 -> [Decision Device] -> bhat
%  Constellation (b0b1b2b3): b0b1 -> I, b2b3 -> Q, Gray: 00->-3, 01->-1, 11->+1, 10->+3
clear; clc; close all;
rng(3);

%% Parameters
P       = sim_params();
Eb      = 1;
SNR_dB  = 0:2:30;
SNR_lin = 10.^(SNR_dB/10);
Nbits_total = 1e6;                   % must be a multiple of 4
Nbatch      = 1e5;                   % must be a multiple of 4
Nloop       = Nbits_total / Nbatch;
BER     = zeros(1, numel(SNR_dB));

%% Simulation
for i = 1:numel(SNR_dB)                          % g. change the noise level
    No   = Eb / SNR_lin(i);                      % SNR = Eb/No
    nerr = 0;
    for q = 1:Nloop
        b     = randi([0 1], 1, Nbatch);         % a.  random bit stream b_k
        x     = qam16_mapper(b, Eb);             % [Fig.1: Level Encoder] -> 16-QAM symbols (4 bits/symbol)
        s     = carrier_modulator(x, P);         % [Fig.1: multiplier x phi(t)] I and Q carriers (Tx)
        [r,h] = rayleigh_channel(s, P);          % [Fig.1: h(t)]  complex channel hr + j*hi
        y     = add_awgn(r, No, P);              % [Fig.1: Sigma, n(t)]  noise nc, ns
        y_inv = channel_inversion(y, h);         % [Fig.1: Channel Inversion]  h known at Rx
        [mI,mQ] = rx_carrier_multiplier(y_inv, P);% [Fig.1: multiplier x phi(t)] I and Q branches (Rx)
        rI    = integrator(mI, P);               % [Fig.1: integral 0..T]  I branch
        rQ    = integrator(mQ, P);               % [Fig.1: integral 0..T]  Q branch
        bhat  = qam16_decision(rI, rQ, Eb);      % [Fig.1: Decision Device, thresholds 0 and +-2a]
        nerr  = nerr + sum(b ~= bhat);
    end
    BER(i) = nerr / Nbits_total;                 % f. BER
    fprintf('16QAM Eb/No = %2d dB   BER = %.3e\n', SNR_dB(i), BER(i));
end

%% Theory (Rayleigh, Gray 16-QAM, nearest-neighbour approximation)
BER_th = (3/4) * 0.5 .* (1 - sqrt(0.4*SNR_lin ./ (1 + 0.4*SNR_lin)));
save('qam16_results.mat', 'SNR_dB', 'BER', 'BER_th');

%% Data for the constellation plot (same chain, Eb/No = 20 dB)
Nsc = 5000;  No = Eb / 10^(20/10);
bs = randi([0 1], 1, 4*Nsc);
xs = qam16_mapper(bs, Eb);                       % [Level Encoder]
ss = carrier_modulator(xs, P);                   % [x phi(t)] Tx
[rs, hs] = rayleigh_channel(ss, P);              % [h(t)]
ys = add_awgn(rs, No, P);                        % [Sigma + n(t)]
yi = channel_inversion(ys, hs);                  % [Channel Inversion]
[mIs, mQs] = rx_carrier_multiplier(yi, P);       % [x phi(t)] Rx
zs = integrator(mIs, P) + 1j*integrator(mQs, P); % [integrators]

%% ===================== PLOTS (end of block) =====================
blue = [0 0.447 0.741];  red = [0.85 0.15 0.10];
green = [0.10 0.60 0.20];  purple = [0.55 0.10 0.65];
a = sqrt(Eb/2.5);

% ---- Figure 1: BER vs Eb/No ----
figure('Name','16-QAM BER','Color','w','Position',[100 100 820 580]);
semilogy(SNR_dB, BER, '-^', 'Color', purple, 'LineWidth', 2.5, ...
         'MarkerSize', 8, 'MarkerFaceColor', purple); hold on;
semilogy(SNR_dB, BER_th, '--', 'Color', green, 'LineWidth', 2.5);
grid on; ylim([1e-5 1]); xlim([min(SNR_dB) max(SNR_dB)]);
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('E_b/N_o (dB)', 'Color','k', 'FontSize',13);
ylabel('Bit Error Rate (BER)', 'Color','k', 'FontSize',13);
title('16-QAM BER', 'Color','k', 'FontSize',14);
legend('Simulation', 'Theory (approx.)', 'Location','southwest', ...
       'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',12);

% ---- Figure 2: constellation after correlators at 20 dB ----
figure('Name','16-QAM constellation','Color','w','Position',[100 100 700 640]);
plot(real(zs), imag(zs), '.', 'Color', blue, 'MarkerSize', 9); hold on;
[Ig, Qg] = meshgrid([-3 -1 1 3]);
xi = a * (Ig(:) + 1j*Qg(:));
plot(real(xi), imag(xi), 'x', 'Color', red, 'MarkerSize', 14, 'LineWidth', 3);
xline(0, 'k-'); yline(0, 'k-');
axis equal; xlim([-4 4]); ylim([-4 4]); grid on;
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('I', 'Color','k', 'FontSize',13); ylabel('Q', 'Color','k', 'FontSize',13);
title('16-QAM Constellation, E_b/N_o = 20 dB', 'Color','k', 'FontSize',14);
legend('Correlator output', 'Ideal symbols', 'Location','northeast', ...
       'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',11);

%% ------------------------------------------------------------------------
%% [Part 2 - File 18/18] Part2_Rayleigh_Fading/Matlab codes/Comparison/compare_all.m
%% ------------------------------------------------------------------------
%% Project Part 2 - Block 4: comparison of BPSK, QPSK and 16-QAM
%  Run bpsk_rayleigh.m, qpsk_rayleigh.m and qam16_rayleigh.m first
%  (each one saves its results to a .mat file).
clear; clc; close all;

bp = load('bpsk_results.mat');
qp = load('qpsk_results.mat');
qa = load('qam16_results.mat');

%% ===================== PLOTS =====================
blue = [0 0.447 0.741];  red = [0.85 0.15 0.10];  purple = [0.55 0.10 0.65];

figure('Name','BER comparison','Color','w','Position',[100 100 900 620]);
semilogy(bp.SNR_dB, bp.BER, '-o', 'Color', blue, 'LineWidth', 2.5, 'MarkerSize', 7,  'MarkerFaceColor', blue); hold on;
semilogy(qp.SNR_dB, qp.BER, '-s', 'Color', red,  'LineWidth', 2.5, 'MarkerSize', 12);
semilogy(qa.SNR_dB, qa.BER, '-^', 'Color', purple, 'LineWidth', 2.5, 'MarkerSize', 8, 'MarkerFaceColor', purple);
semilogy(bp.SNR_dB, bp.BER_th, '--', 'Color', blue,   'LineWidth', 1.5);
semilogy(qp.SNR_dB, qp.BER_th, ':',  'Color', red,    'LineWidth', 2.5);
semilogy(qa.SNR_dB, qa.BER_th, '--', 'Color', purple, 'LineWidth', 1.5);
grid on; ylim([1e-5 1]); xlim([min(bp.SNR_dB) max(bp.SNR_dB)]);
set(gca, 'Color','w', 'XColor','k', 'YColor','k', 'GridColor','k', ...
         'GridAlpha',0.25, 'MinorGridAlpha',0.12, 'FontSize',12, 'LineWidth',1);
xlabel('E_b/N_o (dB)', 'Color','k', 'FontSize',13);
ylabel('Bit Error Rate (BER)', 'Color','k', 'FontSize',13);
title('BPSK, QPSK and 16-QAM over Rayleigh flat fading channel', 'Color','k', 'FontSize',14);
legend('BPSK (sim)','QPSK (sim)','16-QAM (sim)', ...
       'BPSK (theory)','QPSK (theory)','16-QAM (theory, approx.)', ...
       'Location','southwest', 'TextColor','k', 'Color','w', 'EdgeColor','k', 'FontSize',11);
% Note: BPSK and QPSK have identical BER vs Eb/No, so their curves overlap.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  PART 3: 256-SUBCARRIER CODED & INTERLEAVED OFDM OVER FLAT & FREQ-SELECTIVE FADING
%   Rate 1/5 Repetition Coding, Matrix Block Interleaving, Unitary 256-pt IFFT/FFT, CP & All 8 Cases
%   Files in Part 3: 15
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ------------------------------------------------------------------------
%% [Part 3 - File 1/15] Part3_OFDM_System/Matlab codes/Main_Blocks/rep_encoder.m
%% ------------------------------------------------------------------------
function c = rep_encoder(b, N_coded, use_coding)
% BLOCK 1 (Tx): Channel Coding (No Coding or Rate 1/5 Repetition Code)
%
% Inputs:
%   b          : Input data bits matrix (N_data x N_sym), each column = 1 OFDM symbol
%                - No coding      : N_data = N_coded (256 for BPSK, 1024 for 16-QAM)
%                - Rate 1/5 coding: N_data = floor(N_coded / 5) (51 for BPSK, 204 for 16-QAM)
%   N_coded    : Total coded bits per OFDM symbol (256 for BPSK, 1024 for 16-QAM)
%   use_coding : Boolean (false = no coding, true = rate 1/5 repetition)
%
% Output:
%   c          : Coded bits matrix (N_coded x N_sym)

if ~use_coding
    assert(size(b, 1) == N_coded, ...
        'No-coding mode requires %d rows per OFDM symbol.', N_coded);
    c = b;
    return;
end

rep_factor = 5;
N_data = floor(N_coded / rep_factor);       % 51 (BPSK) or 204 (16-QAM)
N_pad  = N_coded - rep_factor * N_data;     % 1  (BPSK) or 4   (16-QAM)
N_sym  = size(b, 2);

assert(size(b, 1) == N_data, ...
    'Rate 1/5 coding requires %d data bits per OFDM symbol (got %d).', N_data, size(b, 1));

% Repeat each bit 5 times along columns, then append zero padding
c_rep = repelem(b, rep_factor, 1);
c     = [c_rep; zeros(N_pad, N_sym)];
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 2/15] Part3_OFDM_System/Matlab codes/Main_Blocks/rep_decoder.m
%% ------------------------------------------------------------------------
function b_hat = rep_decoder(c_hat, N_coded, use_coding)
% BLOCK 1 (Rx): Channel Decoding (No Coding or Rate 1/5 Hard Majority Voting)
%
% Inputs:
%   c_hat      : Received hard-decision bits matrix (N_coded x N_sym)
%   N_coded    : Total coded bits per OFDM symbol (256 for BPSK, 1024 for 16-QAM)
%   use_coding : Boolean (false = no coding, true = rate 1/5 repetition)
%
% Output:
%   b_hat      : Decoded data bits matrix (N_data x N_sym)

assert(size(c_hat, 1) == N_coded, ...
    'Expected %d rows per OFDM symbol (got %d).', N_coded, size(c_hat, 1));

if ~use_coding
    b_hat = c_hat;
    return;
end

rep_factor = 5;
N_data = floor(N_coded / rep_factor);       % 51 (BPSK) or 204 (16-QAM)
N_sym  = size(c_hat, 2);

% 1. Strip the padded zeros at the end of each OFDM symbol
c_valid = c_hat(1 : rep_factor * N_data, :);

% 2. Group every 5 repeated bits into columns and apply majority voting (>= 3)
blocks = reshape(c_valid, rep_factor, []);  % 5 x (N_data * N_sym)
votes  = sum(blocks, 1) >= 3;               % logical 1 x (N_data * N_sym)
b_hat  = double(reshape(votes, N_data, N_sym));
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 3/15] Part3_OFDM_System/Matlab codes/Main_Blocks/block_interleaver.m
%% ------------------------------------------------------------------------
function c_int = block_interleaver(c, n_rows, n_cols)
% BLOCK 2 (Tx): Matrix Block Interleaver
%   Writes bits row-by-row into an (n_rows x n_cols) matrix,
%   then reads them out column-by-column.
%
% Inputs:
%   c      : Coded bits matrix (N_coded x N_sym)
%   n_rows : Number of interleaver rows    (e.g., 16 for BPSK, 32 for 16-QAM)
%   n_cols : Number of interleaver columns (e.g., 16 for BPSK, 32 for 16-QAM)
%
% Output:
%   c_int  : Interleaved bits matrix (same size as c)

L = n_rows * n_cols;
assert(mod(numel(c), L) == 0, ...
    'Total bits (%d) must be a multiple of interleaver size (%d x %d = %d).', ...
    numel(c), n_rows, n_cols, L);

N_blocks = numel(c) / L;

% MATLAB is column-major, so reshape to (n_cols x n_rows) then transpose
% each 2D page -> equivalent to writing row-by-row into (n_rows x n_cols)
tmp   = reshape(c, n_cols, n_rows, N_blocks);
tmp   = permute(tmp, [2, 1, 3]);          % now (n_rows x n_cols x N_blocks)
c_int = reshape(tmp, size(c));            % reads out column-by-column
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 4/15] Part3_OFDM_System/Matlab codes/Main_Blocks/block_deinterleaver.m
%% ------------------------------------------------------------------------
function c_deint = block_deinterleaver(c_int, n_rows, n_cols)
% BLOCK 2 (Rx): Matrix Block De-interleaver
%   Exact inverse of block_interleaver:
%   Writes bits column-by-column into (n_rows x n_cols), reads row-by-row.
%
% Inputs:
%   c_int  : Interleaved bits matrix (N_coded x N_sym)
%   n_rows : Number of interleaver rows
%   n_cols : Number of interleaver columns
%
% Output:
%   c_deint: De-interleaved bits matrix (same size as c_int)

L = n_rows * n_cols;
assert(mod(numel(c_int), L) == 0, ...
    'Total bits (%d) must be a multiple of interleaver size (%d x %d = %d).', ...
    numel(c_int), n_rows, n_cols, L);

N_blocks = numel(c_int) / L;

% Write column-by-column into (n_rows x n_cols), transpose, then read column-by-column (= row-by-row)
tmp     = reshape(c_int, n_rows, n_cols, N_blocks);
tmp     = permute(tmp, [2, 1, 3]);        % now (n_cols x n_rows x N_blocks)
c_deint = reshape(tmp, size(c_int));
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 5/15] Part3_OFDM_System/Matlab codes/Main_Blocks/ofdm_mod.m
%% ------------------------------------------------------------------------
function tx_cp = ofdm_mod(X, N_fft, L_cp)
% BLOCK 3 (Tx): 256-point IFFT + Add Cyclic Extension (Cyclic Prefix)
%
% Inputs:
%   X     : Frequency-domain modulated symbols (N_fft x N_sym)
%   N_fft : IFFT size (256 in Part 3)
%   L_cp  : Cyclic Prefix length in samples (e.g., 32 or 64)
%
% Output:
%   tx_cp : Time-domain OFDM symbols with CP ((N_fft + L_cp) x N_sym)

assert(size(X, 1) == N_fft, ...
    'Input must have %d subcarriers per OFDM symbol (got %d).', N_fft, size(X, 1));

% Unitary IFFT along columns (preserves signal & noise power)
x_time = ifft(X, N_fft, 1) * sqrt(N_fft);

% Add Cyclic Prefix (copy last L_cp samples to the beginning)
if L_cp > 0
    tx_cp = [x_time(end - L_cp + 1 : end, :); x_time];
else
    tx_cp = x_time;
end
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 6/15] Part3_OFDM_System/Matlab codes/Main_Blocks/ofdm_demod.m
%% ------------------------------------------------------------------------
function Y = ofdm_demod(rx_cp, N_fft, L_cp)
% BLOCK 3 (Rx): Remove Cyclic Prefix + 256-point FFT
%
% Inputs:
%   rx_cp : Received time-domain OFDM symbols with CP ((N_fft + L_cp) x N_sym)
%   N_fft : FFT size (256 in Part 3)
%   L_cp  : Cyclic Prefix length in samples
%
% Output:
%   Y     : Received frequency-domain symbols (N_fft x N_sym)

assert(size(rx_cp, 1) == N_fft + L_cp, ...
    'Expected %d samples per OFDM symbol (got %d).', N_fft + L_cp, size(rx_cp, 1));

% Remove Cyclic Prefix
rx_no_cp = rx_cp(L_cp + 1 : end, :);

% Unitary FFT along columns
Y = fft(rx_no_cp, N_fft, 1) / sqrt(N_fft);
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 7/15] Part3_OFDM_System/Matlab codes/Main_Blocks/ofdm_channel.m
%% ------------------------------------------------------------------------
function [rx_cp, H] = ofdm_channel(tx_cp, N_fft, L_cp, No, channel_type)
% BLOCK 4 (Channel): Rayleigh Flat Fading or Frequency-Selective Fading + AWGN
%
% Inputs:
%   tx_cp        : Transmitted time-domain OFDM symbols with CP ((N_fft+L_cp) x N_sym)
%   N_fft        : FFT size (256)
%   L_cp         : Cyclic Prefix length
%   No           : Noise PSD (complex AWGN variance = No/2 per I/Q component)
%   channel_type : 'flat' or 'freq_selective'
%
% Outputs:
%   rx_cp        : Received time-domain OFDM symbols with CP ((N_fft+L_cp) x N_sym)
%   H            : Complex frequency-domain channel gain (for equalization at Rx)
%                  - 'flat'          : (1 x N_sym)     same h for all 256 subcarriers
%                  - 'freq_selective': (N_fft x N_sym) independent H_k per subcarrier

N_sym = size(tx_cp, 2);

switch lower(channel_type)
    case 'flat'
        % Rayleigh flat fading: hr, hi ~ N(0, 1/2), constant over one OFDM symbol
        H = sqrt(1/2) * (randn(1, N_sym) + 1j*randn(1, N_sym));
        r_cp = tx_cp .* H;

    case 'freq_selective'
        % Independent Rayleigh fading per sub-channel, modeled in frequency domain
        H = sqrt(1/2) * (randn(N_fft, N_sym) + 1j*randn(N_fft, N_sym));

        % Apply H_k in frequency domain, convert back to time domain + CP
        x_no_cp = tx_cp(L_cp + 1 : end, :);
        X_freq  = fft(x_no_cp, N_fft, 1) / sqrt(N_fft);
        r_time  = ifft(H .* X_freq, N_fft, 1) * sqrt(N_fft);
        if L_cp > 0
            r_cp = [r_time(end - L_cp + 1 : end, :); r_time];
        else
            r_cp = r_time;
        end

    otherwise
        error('Unknown channel_type "%s". Use ''flat'' or ''freq_selective''.', channel_type);
end

% Add Complex AWGN: nc, ns ~ N(0, No/2)
noise = sqrt(No/2) * (randn(size(r_cp)) + 1j*randn(size(r_cp)));
rx_cp = r_cp + noise;
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 8/15] Part3_OFDM_System/Matlab codes/Main_Blocks/ofdm_equalizer.m
%% ------------------------------------------------------------------------
function X_eq = ofdm_equalizer(Y, H)
% BLOCK 4 (Rx): Frequency-Domain Channel Inversion (Zero-Forcing Equalizer)
%   Assumes perfect Channel State Information (CSI) at the receiver.
%
% Inputs:
%   Y    : Received frequency-domain symbols after FFT (N_fft x N_sym)
%   H    : Complex channel gain (1 x N_sym for flat, or N_fft x N_sym for freq_selective)
%
% Output:
%   X_eq : Equalized frequency-domain symbols (N_fft x N_sym)

X_eq = Y ./ H;
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 9/15] Part3_OFDM_System/Matlab codes/BPSK/bpsk_encoder.m
%% ------------------------------------------------------------------------
function x = bpsk_encoder(b, Eb)
% Polar NRZ Level Encoder (reused from Part 2)
%   b_k = 0 -> x_k = -sqrt(Eb),   b_k = 1 -> x_k = +sqrt(Eb)
x = sqrt(Eb) * (2*b - 1);
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 10/15] Part3_OFDM_System/Matlab codes/BPSK/bpsk_decision.m
%% ------------------------------------------------------------------------
function bhat = bpsk_decision(rI)
% Decision Device, Threshold = 0 (reused from Part 2)
%   rI > 0 -> bhat = 1,   rI <= 0 -> bhat = 0
bhat = double(rI > 0);
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 11/15] Part3_OFDM_System/Matlab codes/BPSK/ofdm_bpsk.m
%% ------------------------------------------------------------------------
%% Project Part 3 - BPSK OFDM System Simulation
%  Chain: Data bits -> Coding -> Interleaver -> BPSK Mapper -> 256-pt IFFT
%         -> Add CP -> Channel (Flat / Freq-Selective + AWGN)
%         -> Remove CP -> 256-pt FFT -> Equalizer -> BPSK Demapper
%         -> De-interleaver -> Decoder
clear; clc; close all;
rng(1);

% Automatically add Main_Blocks folder to MATLAB path
this_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(this_dir, '..', 'Main_Blocks'));

%% System Parameters
N_fft    = 256;          % 256-point IFFT/FFT
L_cp     = 32;           % Cyclic Prefix length (N_fft / 8)
N_coded  = 256;          % BPSK: 1 bit/subcarrier -> 256 coded bits per OFDM symbol
int_rows = 16;           % Interleaver size: 16 x 16 = 256 bits (1 OFDM symbol)
int_cols = 16;

Eb       = 1;            % Energy per information bit
SNR_dB   = 0:2:30;       % Eb/No in dB (matching Part 2 range)
SNR_lin  = 10.^(SNR_dB / 10);

N_batch        = 2000;   % OFDM symbols per batch
N_loop_uncoded = 2;      % 4,000 OFDM symbols -> ~1.02M bits per SNR point
N_loop_coded   = 5;      % 10,000 OFDM symbols -> 510k info bits per SNR point

% Fair energy comparison: rate 1/5 splits Eb across 5 coded bits (Ec = Eb/5).
% Set to false if comparing at equal coded-bit (channel) SNR instead of info Eb/No.
fair_Eb_scaling = true;

%% Define the 4 Required Scenarios
cases = {
    'flat',           false, 'Flat Fading - No Coding';
    'flat',           true,  'Flat Fading - Rate 1/5 Coding';
    'freq_selective', false, 'Freq-Selective - No Coding';
    'freq_selective', true,  'Freq-Selective - Rate 1/5 Coding'
};

BER = zeros(4, numel(SNR_dB));

%% Run Simulation for All 4 Cases
for c_idx = 1:4
    ch_type    = cases{c_idx, 1};
    use_coding = cases{c_idx, 2};
    label      = cases{c_idx, 3};

    if use_coding
        R      = 1/5;
        N_data = floor(N_coded / 5);   % 51 data bits + 1 zero pad = 256 bits
        N_loop = N_loop_coded;
    else
        R      = 1;
        N_data = N_coded;              % 256 data bits
        N_loop = N_loop_uncoded;
    end

    Ec = fair_Eb_scaling * (R * Eb) + (~fair_Eb_scaling) * Eb;
    Nbits_total = N_data * N_batch * N_loop;

    fprintf('\n--- Running: %s ---\n', label);
    for i = 1:numel(SNR_dB)
        No   = Eb / SNR_lin(i);
        nerr = 0;

        for q = 1:N_loop
            % Transmitter
            b     = randi([0 1], N_data, N_batch);
            c     = rep_encoder(b, N_coded, use_coding);
            c_int = block_interleaver(c, int_rows, int_cols);
            X     = bpsk_encoder(c_int, Ec);
            tx_cp = ofdm_mod(X, N_fft, L_cp);

            % Channel (Flat or Frequency-Selective Rayleigh + AWGN)
            [rx_cp, H] = ofdm_channel(tx_cp, N_fft, L_cp, No, ch_type);

            % Receiver
            Y         = ofdm_demod(rx_cp, N_fft, L_cp);
            X_eq      = ofdm_equalizer(Y, H);
            c_int_hat = bpsk_decision(real(X_eq));
            c_hat     = block_deinterleaver(c_int_hat, int_rows, int_cols);
            b_hat     = rep_decoder(c_hat, N_coded, use_coding);

            nerr = nerr + sum(b ~= b_hat, 'all');
        end

        BER(c_idx, i) = nerr / Nbits_total;
        fprintf('  Eb/No = %2d dB | BER = %.3e\n', SNR_dB(i), BER(c_idx, i));
    end
end

%% Reference Theory (Uncoded BPSK over Rayleigh Fading - matches Part 2)
BER_th = 0.5 * (1 - sqrt(SNR_lin ./ (1 + SNR_lin)));

% Save results in "Matlab codes" folder (matching Part 2 convention)
save(fullfile(this_dir, '..', 'ofdm_bpsk_results.mat'), 'SNR_dB', 'BER', 'BER_th', 'cases');

%% ===================== PLOT =====================
blue   = [0 0.447 0.741];
red    = [0.85 0.15 0.10];
green  = [0.10 0.60 0.20];
purple = [0.55 0.10 0.65];

figure('Name', 'BPSK OFDM BER', 'Color', 'w', 'Position', [100 100 900 620]);
semilogy(SNR_dB, BER(1,:), '-o', 'Color', blue,   'LineWidth', 2.2, 'MarkerSize', 7, 'MarkerFaceColor', blue); hold on;
semilogy(SNR_dB, BER(2,:), '-s', 'Color', red,    'LineWidth', 2.2, 'MarkerSize', 8, 'MarkerFaceColor', red);
semilogy(SNR_dB, BER(3,:), '-^', 'Color', purple, 'LineWidth', 2.2, 'MarkerSize', 8);
semilogy(SNR_dB, BER(4,:), '-d', 'Color', green,  'LineWidth', 2.5, 'MarkerSize', 8, 'MarkerFaceColor', green);
semilogy(SNR_dB, BER_th,   'k--', 'LineWidth', 1.6);

grid on; ylim([1e-5 1]); xlim([min(SNR_dB) max(SNR_dB)]);
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', ...
         'GridAlpha', 0.25, 'MinorGridAlpha', 0.12, 'FontSize', 12, 'LineWidth', 1);
xlabel('E_b/N_o (dB)', 'Color', 'k', 'FontSize', 13);
ylabel('Bit Error Rate (BER)', 'Color', 'k', 'FontSize', 13);
title('BPSK OFDM BER over Flat and Frequency-Selective Rayleigh Fading', 'Color', 'k', 'FontSize', 14);
legend(cases{1,3}, cases{2,3}, cases{3,3}, cases{4,3}, 'Rayleigh Uncoded (Theory)', ...
       'Location', 'southwest', 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k', 'FontSize', 11);

%% ------------------------------------------------------------------------
%% [Part 3 - File 12/15] Part3_OFDM_System/Matlab codes/QAM16/qam16_mapper.m
%% ------------------------------------------------------------------------
function x = qam16_mapper(b, Eb)
% 16-QAM symbol mapper (reused from Part 2)
% Constellation (b0 b1 b2 b3): b0b1 -> I, b2b3 -> Q, Gray coded:
%   00 -> -3,  01 -> -1,  11 -> +1,  10 -> +3
% Average Es = 10*a^2 = 4*Eb  ->  a = sqrt(Eb/2.5)
a = sqrt(Eb/2.5);
B = reshape(b, 4, []);                       % rows = b0 b1 b2 b3
I = (2*B(1,:) - 1) .* (3 - 2*B(2,:));
Q = (2*B(3,:) - 1) .* (3 - 2*B(4,:));
x = a * (I + 1j*Q);
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 13/15] Part3_OFDM_System/Matlab codes/QAM16/qam16_decision.m
%% ------------------------------------------------------------------------
function bhat = qam16_decision(rI, rQ, Eb)
% 16-QAM Decision Device, thresholds 0 and +-2a (reused from Part 2)
%   b0 = sign(I),  b1 = (|I| < 2)
%   b2 = sign(Q),  b3 = (|Q| < 2)
a  = sqrt(Eb/2.5);
I  = rI / a;   Q = rQ / a;
Bh = zeros(4, numel(rI));
Bh(1,:) = I > 0;
Bh(2,:) = abs(I) < 2;
Bh(3,:) = Q > 0;
Bh(4,:) = abs(Q) < 2;
bhat = Bh(:).';
end

%% ------------------------------------------------------------------------
%% [Part 3 - File 14/15] Part3_OFDM_System/Matlab codes/QAM16/ofdm_qam16.m
%% ------------------------------------------------------------------------
%% Project Part 3 - 16-QAM OFDM System Simulation
%  Chain: Data bits -> Coding -> Interleaver (32x32) -> 16-QAM Mapper -> 256-pt IFFT
%         -> Add CP -> Channel (Flat / Freq-Selective + AWGN)
%         -> Remove CP -> 256-pt FFT -> Equalizer -> 16-QAM Demapper
%         -> De-interleaver (32x32) -> Decoder
clear; clc; close all;
rng(2);

% Automatically add Main_Blocks folder to MATLAB path
this_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(this_dir, '..', 'Main_Blocks'));

%% System Parameters
N_fft    = 256;          % 256-point IFFT/FFT
L_cp     = 32;           % Cyclic Prefix length (N_fft / 8)
N_coded  = 1024;         % 16-QAM: 4 bits/subcarrier -> 1024 coded bits per OFDM symbol
int_rows = 32;           % Interleaver size: 32 x 32 = 1024 bits (from handout)
int_cols = 32;

Eb       = 1;            % Energy per information bit
SNR_dB   = 0:2:30;       % Eb/No in dB (matching Part 2 range)
SNR_lin  = 10.^(SNR_dB / 10);

N_batch        = 2000;   % OFDM symbols per batch
N_loop_uncoded = 3;      % 6,000 OFDM symbols -> ~6.1M bits per SNR point
N_loop_coded   = 4;      % 8,000 OFDM symbols -> ~1.6M info bits per SNR point

% Fair energy comparison: rate 1/5 splits Eb across 5 coded bits (Ec = Eb/5).
fair_Eb_scaling = true;

%% Define the 4 Required Scenarios
cases = {
    'flat',           false, 'Flat Fading - No Coding';
    'flat',           true,  'Flat Fading - Rate 1/5 Coding';
    'freq_selective', false, 'Freq-Selective - No Coding';
    'freq_selective', true,  'Freq-Selective - Rate 1/5 Coding'
};

BER = zeros(4, numel(SNR_dB));

%% Run Simulation for All 4 Cases
for c_idx = 1:4
    ch_type    = cases{c_idx, 1};
    use_coding = cases{c_idx, 2};
    label      = cases{c_idx, 3};

    if use_coding
        R      = 1/5;
        N_data = floor(N_coded / 5);   % 204 data bits + 4 zero pads = 1024 bits
        N_loop = N_loop_coded;
    else
        R      = 1;
        N_data = N_coded;              % 1024 data bits
        N_loop = N_loop_uncoded;
    end

    Ec = fair_Eb_scaling * (R * Eb) + (~fair_Eb_scaling) * Eb;
    Nbits_total = N_data * N_batch * N_loop;

    fprintf('\n--- Running: %s ---\n', label);
    for i = 1:numel(SNR_dB)
        No   = Eb / SNR_lin(i);
        nerr = 0;

        for q = 1:N_loop
            % Transmitter
            b     = randi([0 1], N_data, N_batch);
            c     = rep_encoder(b, N_coded, use_coding);
            c_int = block_interleaver(c, int_rows, int_cols);
            X     = reshape(qam16_mapper(c_int, Ec), N_fft, N_batch);
            tx_cp = ofdm_mod(X, N_fft, L_cp);

            % Channel (Flat or Frequency-Selective Rayleigh + AWGN)
            [rx_cp, H] = ofdm_channel(tx_cp, N_fft, L_cp, No, ch_type);

            % Receiver
            Y         = ofdm_demod(rx_cp, N_fft, L_cp);
            X_eq      = ofdm_equalizer(Y, H);
            b_rx_vec  = qam16_decision(real(X_eq(:).'), imag(X_eq(:).'), Ec);
            c_int_hat = reshape(b_rx_vec, N_coded, N_batch);
            c_hat     = block_deinterleaver(c_int_hat, int_rows, int_cols);
            b_hat     = rep_decoder(c_hat, N_coded, use_coding);

            nerr = nerr + sum(b ~= b_hat, 'all');
        end

        BER(c_idx, i) = nerr / Nbits_total;
        fprintf('  Eb/No = %2d dB | BER = %.3e\n', SNR_dB(i), BER(c_idx, i));
    end
end

%% Reference Theory (Uncoded Gray 16-QAM over Rayleigh Fading - matches Part 2)
BER_th = (3/4) * 0.5 .* (1 - sqrt(0.4 * SNR_lin ./ (1 + 0.4 * SNR_lin)));

% Save results in "Matlab codes" folder (matching Part 2 convention)
save(fullfile(this_dir, '..', 'ofdm_qam16_results.mat'), 'SNR_dB', 'BER', 'BER_th', 'cases');

%% ===================== PLOT =====================
blue   = [0 0.447 0.741];
red    = [0.85 0.15 0.10];
green  = [0.10 0.60 0.20];
purple = [0.55 0.10 0.65];

figure('Name', '16-QAM OFDM BER', 'Color', 'w', 'Position', [100 100 900 620]);
semilogy(SNR_dB, BER(1,:), '-o', 'Color', blue,   'LineWidth', 2.2, 'MarkerSize', 7, 'MarkerFaceColor', blue); hold on;
semilogy(SNR_dB, BER(2,:), '-s', 'Color', red,    'LineWidth', 2.2, 'MarkerSize', 8, 'MarkerFaceColor', red);
semilogy(SNR_dB, BER(3,:), '-^', 'Color', purple, 'LineWidth', 2.2, 'MarkerSize', 8);
semilogy(SNR_dB, BER(4,:), '-d', 'Color', green,  'LineWidth', 2.5, 'MarkerSize', 8, 'MarkerFaceColor', green);
semilogy(SNR_dB, BER_th,   'k--', 'LineWidth', 1.6);

grid on; ylim([1e-5 1]); xlim([min(SNR_dB) max(SNR_dB)]);
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', ...
         'GridAlpha', 0.25, 'MinorGridAlpha', 0.12, 'FontSize', 12, 'LineWidth', 1);
xlabel('E_b/N_o (dB)', 'Color', 'k', 'FontSize', 13);
ylabel('Bit Error Rate (BER)', 'Color', 'k', 'FontSize', 13);
title('16-QAM OFDM BER over Flat and Frequency-Selective Rayleigh Fading', 'Color', 'k', 'FontSize', 14);
legend(cases{1,3}, cases{2,3}, cases{3,3}, cases{4,3}, 'Rayleigh Uncoded (Theory, approx.)', ...
       'Location', 'southwest', 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k', 'FontSize', 11);

%% ------------------------------------------------------------------------
%% [Part 3 - File 15/15] Part3_OFDM_System/Matlab codes/Comparison/compare_ofdm_all.m
%% ------------------------------------------------------------------------
%% Project Part 3 - Combined Comparison of All 8 OFDM Cases (BPSK & 16-QAM)
%  Run BPSK/ofdm_bpsk.m and QAM16/ofdm_qam16.m first to generate the .mat files.
clear; clc; close all;

this_dir  = fileparts(mfilename('fullpath'));
codes_dir = fileparts(this_dir);

bp = load(fullfile(codes_dir, 'ofdm_bpsk_results.mat'));
qa = load(fullfile(codes_dir, 'ofdm_qam16_results.mat'));

blue   = [0 0.447 0.741];
red    = [0.85 0.15 0.10];
purple = [0.55 0.10 0.65];
green  = [0.10 0.60 0.20];

%% Plot: All 8 Cases Overlaid (Solid = BPSK, Dashed = 16-QAM)
figure('Name', 'OFDM Combined Comparison (All 8 Cases)', 'Color', 'w', 'Position', [100 100 940 620]);

% BPSK (4 cases) - solid lines, filled markers
semilogy(bp.SNR_dB, bp.BER(1,:), '-o', 'Color', blue,   'LineWidth', 2.0, 'MarkerSize', 6.5, 'MarkerFaceColor', blue); hold on;
semilogy(bp.SNR_dB, bp.BER(2,:), '-s', 'Color', red,    'LineWidth', 2.0, 'MarkerSize', 6.5, 'MarkerFaceColor', red);
semilogy(bp.SNR_dB, bp.BER(3,:), '-^', 'Color', purple, 'LineWidth', 2.0, 'MarkerSize', 7.0, 'MarkerFaceColor', purple);
semilogy(bp.SNR_dB, bp.BER(4,:), '-d', 'Color', green,  'LineWidth', 2.4, 'MarkerSize', 7.0, 'MarkerFaceColor', green);

% 16-QAM (4 cases) - dashed lines, hollow (white-filled) markers
semilogy(qa.SNR_dB, qa.BER(1,:), '--o', 'Color', blue,   'LineWidth', 2.0, 'MarkerSize', 6.5, 'MarkerFaceColor', 'w');
semilogy(qa.SNR_dB, qa.BER(2,:), '--s', 'Color', red,    'LineWidth', 2.0, 'MarkerSize', 6.5, 'MarkerFaceColor', 'w');
semilogy(qa.SNR_dB, qa.BER(3,:), '--^', 'Color', purple, 'LineWidth', 2.0, 'MarkerSize', 7.0, 'MarkerFaceColor', 'w');
semilogy(qa.SNR_dB, qa.BER(4,:), '--d', 'Color', green,  'LineWidth', 2.4, 'MarkerSize', 7.0, 'MarkerFaceColor', 'w');

grid on; ylim([1e-5 1]); xlim([0 30]);
set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', ...
         'GridAlpha', 0.25, 'MinorGridAlpha', 0.12, 'FontSize', 12, 'LineWidth', 1);
xlabel('E_b/N_o (dB)', 'Color', 'k', 'FontSize', 13);
ylabel('Bit Error Rate (BER)', 'Color', 'k', 'FontSize', 13);
title('All 8 Cases: BPSK vs. 16-QAM OFDM over Flat & Freq-Selective Fading', 'Color', 'k', 'FontSize', 13.5);
legend('BPSK: Flat - No Coding',        'BPSK: Flat - Rate 1/5 Coding', ...
       'BPSK: Freq-Sel. - No Coding',   'BPSK: Freq-Sel. - Rate 1/5 Coding', ...
       '16-QAM: Flat - No Coding',      '16-QAM: Flat - Rate 1/5 Coding', ...
       '16-QAM: Freq-Sel. - No Coding', '16-QAM: Freq-Sel. - Rate 1/5 Coding', ...
       'Location', 'southwest', 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k', 'FontSize', 9.5);


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  PART 4: CHANNEL CODING WITH HAMMING AND BCH CODES OVER AWGN
%   BPSK with (7,4) & (15,11) Hamming Codes; 16-QAM & QPSK with (255,131) BCH Code
%   Files in Part 4: 3
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% ------------------------------------------------------------------------
%% [Part 4 - File 1/3] Part4_Error_Control_Coding/Matlab codes/BPSK_7_4_Hamming_Code.m
%% ------------------------------------------------------------------------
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

%% ------------------------------------------------------------------------
%% [Part 4 - File 2/3] Part4_Error_Control_Coding/Matlab codes/BPSK_15_11_Hamming_Code.m
%% ------------------------------------------------------------------------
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

%% ------------------------------------------------------------------------
%% [Part 4 - File 3/3] Part4_Error_Control_Coding/Matlab codes/Part_4_16_QAM_255_131_Hamming_Code.m
%% ------------------------------------------------------------------------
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

