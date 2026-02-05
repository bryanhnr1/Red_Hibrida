clear; close all; clc;

%% Parámetros
f = 50;                  
Fs = 10000;              
T  = 1/f;
t  = 0:1/Fs:8*T;         
Num_t = length(t);
N = Num_t/8;           

%% Señales sinusoidales 
base = sin(2*pi*f*t);
shift_10  = round(10/360  * N);   % A,B
shift_11  = round(-10/360  * N);   % C,D
shift_90  = round(-90/360 * N);
shift_180 = round(-180/360* N);

A = circshift(base, shift_10);
B = circshift(base, shift_10);
C = circshift(base, shift_11);
D = circshift(base, shift_11);

% Salidas Hídrido Sin Ruido
% H1
H1_3 = circshift(A, shift_180) + B;
H1_4 = circshift(A, shift_90) + circshift(circshift(B, round(90/360*N)), shift_180);

% H2
C_2 = circshift(C, shift_180);
D_2 = circshift(D, shift_180);
H2_3 = circshift(circshift(C, shift_90), shift_180) + circshift(D, shift_90);
H2_4 = C_2 + D_2;

% H3
h_1 = circshift(H1_3, shift_180);
h_2 = circshift(H2_3, shift_90 );
H3_3 = h_1 + h_2;
h_3 = circshift(H1_3, shift_90 );
h_4 = circshift(H2_3, shift_180);
H3_4 = h_3 + h_4;

% H4
h_43_1 = circshift(H1_4, shift_180);
h_43_2 = circshift(H2_4, shift_90 );
H4_3 = h_43_1 + h_43_2;
h_44_1 = circshift(H1_4, shift_90 );
h_44_2 = circshift(H2_4, shift_180);
H4_4 = h_44_1 + h_44_2;

labels = {'H1\_3','H1\_4','H2\_3','H2\_4','H3\_3','H3\_4','H4\_3','H4\_4'};
S_clean = {H1_3,H1_4,H2_3,H2_4,H3_3,H3_4,H4_3,H4_4};

%% Aplicación de ruido y filtro
snr_db = 20;                 % relación senal a ruido
fc     = 60;                 
orden  = 6;                  
[b_f, a_f] = butter(orden, fc/(Fs/2), 'low');

% ruido en cada canal
A_r = awgn(A, snr_db, 'measured');
B_r = awgn(B, snr_db, 'measured');
C_r = awgn(C, snr_db, 'measured');
D_r = awgn(D, snr_db, 'measured');

% Híbridos con ruido
H1_3_r = circshift(A_r, shift_180) + B_r;
H1_4_r = circshift(A_r, shift_90)  + circshift(circshift(B_r, round(90/360*N)), shift_180);
C_2_r  = circshift(C_r, shift_180);
D_2_r  = circshift(D_r, shift_180);
H2_3_r = circshift(circshift(C_r, shift_90), shift_180) + circshift(D_r, shift_90);
H2_4_r = C_2_r + D_2_r;
h_1_r  = circshift(H1_3_r, shift_180);
h_2_r  = circshift(H2_3_r, shift_90 );
H3_3_r = h_1_r + h_2_r;
h_3_r  = circshift(H1_3_r, shift_90 );
h_4_r  = circshift(H2_3_r, shift_180);
H3_4_r = h_3_r + h_4_r;
h_43_1_r = circshift(H1_4_r, shift_180);
h_43_2_r = circshift(H2_4_r, shift_90 );
H4_3_r   = h_43_1_r + h_43_2_r;
h_44_1_r = circshift(H1_4_r, shift_90 );
h_44_2_r = circshift(H2_4_r, shift_180);
H4_4_r   = h_44_1_r + h_44_2_r;

S_noisy = {H1_3_r,H1_4_r,H2_3_r,H2_4_r,H3_3_r,H3_4_r,H4_3_r,H4_4_r};

% Híbridos con ruido y pasado por el filtro
H1_3_rf = filtfilt(b_f, a_f, H1_3_r);
H1_4_rf = filtfilt(b_f, a_f, H1_4_r);
H2_3_rf = filtfilt(b_f, a_f, H2_3_r);
H2_4_rf = filtfilt(b_f, a_f, H2_4_r);
H3_3_rf = filtfilt(b_f, a_f, H3_3_r);
H3_4_rf = filtfilt(b_f, a_f, H3_4_r);
H4_3_rf = filtfilt(b_f, a_f, H4_3_r);
H4_4_rf = filtfilt(b_f, a_f, H4_4_r);

S_filt = {H1_3_rf,H1_4_rf,H2_3_rf,H2_4_rf,H3_3_rf,H3_4_rf,H4_3_rf,H4_4_rf};

%% Gráfica de resultados
cols = lines(8);

% Gráfica Sin ruido
figure('Name','Salidas Híbridos - SIN RUIDO','NumberTitle','off');
hold on;
for i=1:8, plot(t,S_clean{i},'LineWidth',1.5,'Color',cols(i,:)); end
grid on; xlim([0 0.15]); xlabel('Tiempo (s)'); ylabel('Amplitud');
title('Salidas Híbridos - SIN RUIDO');
legend(labels,'Location','bestoutside'); hold off;

% Grafica + ruido
figure('Name','Salidas Híbridos - CON RUIDO','NumberTitle','off');
hold on;
for i=1:8, plot(t,S_noisy{i},'LineWidth',1.3,'Color',cols(i,:)); end
grid on; xlim([0 0.15]); xlabel('Tiempo (s)'); ylabel('Amplitud');
title('Salidas Híbridos - CON RUIDO');
legend(labels,'Location','bestoutside'); hold off;

% Gráficas aplicado el ruido y filtro
figure('Name','Salidas Híbridos- CON FILTRO ','NumberTitle','off');
hold on;
for i=1:8, plot(t,S_filt{i},'LineWidth',1.6,'Color',cols(i,:)); end
grid on; xlim([0 0.15]); xlabel('Tiempo (s)'); ylabel('Amplitud');
title('Salidas Híbridos- CON FILTRO');
legend(labels,'Location','bestoutside'); hold off;

%% Cálculo de error
k = 1.5;         % ganancia
calcErrorPct = @(Sigma,Delta) abs(mean( k * real(Delta ./ Sigma) )) * 100;  

% Elevación: Delta = H4_3_f, Sigma = H4_4_f 
fase_H4_4_f  = angle(H4_4_rf);
Delta_elev_f = H4_3_rf .* exp(-1j*fase_H4_4_f);
Sigma_elev_f = H4_4_rf;

% Azimut: Delta = H4_4_f, Sigma = H4_3_f
fase_H4_3_f  = angle(H4_3_rf);
Delta_az_f   = H4_4_rf .* exp(-1j*fase_H4_3_f);
Sigma_az_f   = H4_3_rf;

% Selección por picos 
thr = 0.5;
[p_f, l_f] = findpeaks(abs(Sigma_elev_f));
if isempty(p_f)
    idx_f = 1:numel(Sigma_elev_f);
else
    idx_f = l_f(abs(Sigma_elev_f(l_f)) > thr*max(p_f));
end

eps_elev_f_pct = calcErrorPct(Sigma_elev_f(idx_f), Delta_elev_f(idx_f));
eps_az_f_pct   = calcErrorPct(Sigma_az_f(idx_f),   Delta_az_f(idx_f));

% Impresión de error
fprintf('Cálculo de Error\n');
fprintf('FILTRADAS   -> Elev: %7.4f%% | Azim: %7.4f%%\n', eps_elev_f_pct, eps_az_f_pct);