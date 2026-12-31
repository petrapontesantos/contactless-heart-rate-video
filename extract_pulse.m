%% ------------------ POS Method: Pulse Signal Extraction ------------------
% Parâmetros
load('RGB_Signal.mat', 'sinal_RGB');
Fs = round(video.FrameRate);% taxa de amostragem (frames por segundo)
window_duration = 1.6;% janela deslizante (recomendado: 1.6 s)
lf = round(Fs * window_duration); % comprimento da janela

N = size(sinal_RGB, 1);
pulseSignal = [];

% Matriz de projeção POS
P = [0 1 -1; -2 1 1];

for n = lf:N
    % Janela de RGBs
    C = sinal_RGB(n-lf+1:n, :)';  % 3 x lf

    % 1) Normalização temporal
    mu = mean(C, 2);  % média de R, G, B
    Cn = C ./ mu;     % normalizado por canal

    % 2) Projeção ortogonal à pele
    S = P * Cn;       % 2 x lf

    % 3) Alpha tuning
    alpha = std(S(1,:)) / std(S(2,:));
    h = S(1,:) + alpha * S(2,:);

    % 4) Último valor de h(n) entra no sinal final
    pulseSignal = [pulseSignal, h(end)];
end

pulseSignal = pulseSignal(:);  % vetor coluna
time = (1:length(pulseSignal))' / Fs;

%% ------------------ Filtragem (Butterworth) ------------------
% Bandpass entre 0.8 e 2.5 Hz (48–150 bpm)
[b, a] = butter(2, [0.8 2.5] / (Fs/2), 'bandpass');
pulseFiltered = filtfilt(b, a, pulseSignal);

% Visualizar sinal filtrado
figure;
plot(time, pulseFiltered);
xlabel('Time (s)');
ylabel('Amplitude');
title('Sinal de Pulso (POS + filtrado)');

%% ------------------ Detecção de Picos ------------------
[pks, locs] = findpeaks(pulseFiltered, 'MinPeakDistance', round(0.4*Fs)); % mínimo ~150 bpm

RR_intervals = diff(locs) / Fs;  % em segundos

% Frequência cardíaca média
HR_mean = 60 / mean(RR_intervals);

%% ------------------ HRV: SDNN e RMSSD ------------------
SDNN = std(RR_intervals) * 1000;  % em milissegundos
diff_RR = diff(RR_intervals);
RMSSD = sqrt(mean(diff_RR.^2)) * 1000;  % em milissegundos

%%
%% ------------------ Visualização dos Picos no Sinal ------------------

figure;
plot(time, pulseFiltered, 'b'); hold on;
plot(locs/Fs, pks, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');  % picos em vermelho
xlabel('Tempo (s)');
ylabel('Amplitude do Pulso');
title('Sinal rPPG com Detecção de Picos');
legend('Sinal Filtrado', 'Picos Detectados');
grid on;

%% ------------------ Frequência Cardíaca ao Longo do Tempo ------------------

% Calcular HR instantâneo entre cada par de picos
HR_inst = 60 ./ RR_intervals;
HR_time = time(locs(2:end));  % tempo correspondente a cada HR

figure;
plot(HR_time, HR_inst, '-o', 'LineWidth', 1.5, 'MarkerFaceColor', 'g');
xlabel('Tempo (s)');
ylabel('Frequência Cardíaca (bpm)');
title('Frequência Cardíaca ao Longo do Tempo');
grid on;


%% ------------------ Resultados ------------------
fprintf('\n--- RESULTADOS ---\n');
fprintf('HR médio: %.2f bpm\n', HR_mean);
fprintf('SDNN: %.2f ms\n', SDNN);
fprintf('RMSSD: %.2f ms\n', RMSSD);

% Salvar resultados
save('HRV_results.mat', 'pulseFiltered', 'HR_mean', 'SDNN', 'RMSSD', 'RR_intervals', 'locs');
